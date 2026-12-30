#!/bin/bash

# Copyright AppsCode Inc. and Contributors
#
# Licensed under the AppsCode Community License 1.0.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     https://github.com/appscode/licenses/raw/1.0.0/AppsCode-Community-1.0.0.md
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# Runs the OLM bundle of this checkout on a kind cluster and takes the sample
# CR through install, upgrade and uninstall with the RBAC the bundle ships.
#
#   kind create cluster --name kubevault-olm
#   KIND_CLUSTER=kubevault-olm OPERATOR_SDK=/path/to/operator-sdk ./hack/scripts/olm-e2e.sh
#
# Needs docker, kind, kubectl, helm, operator-sdk, jq and python3 with PyYAML.
#
# With BYTEBUILDERS_LICENSE_TOKEN set, a license is put into the CR and the
# vault operator must become Available too. The license ends up in the CR, the
# Helm release and the manifest diffs logged by helm-operator: do not dump
# any of those.

set -eou pipefail

KIND_CLUSTER=${KIND_CLUSTER:-kubevault-olm}
OPERATOR_SDK=${OPERATOR_SDK:-operator-sdk}
OPERATOR_NS=kubevault-installer-system
APP_NS=kubevault-e2e
CR=kubevault-sample
REGISTRY=$KIND_CLUSTER-registry
OPERATOR_IMG=localhost/kubevault-installer:e2e

cd "$(dirname "${BASH_SOURCE[0]}")/../.."
WORKDIR=$(mktemp -d)
export KUBECONFIG=$WORKDIR/kubeconfig

# only the JSON and klog lines, without anything that looks like key material.
# client-go reports denied list and watch calls in klog lines.
operator_logs() {
    kubectl logs -n $OPERATOR_NS deployment/kubevault-installer-manager -c manager |
        { grep -E '^([{]|[IWEF][0-9]{4} )' || true; } | sed -E 's#[A-Za-z0-9+/=]{64,}#<redacted>#g'
}

cleanup() {
    rc=$?
    if [ $rc -ne 0 ] && [ -s "$KUBECONFIG" ]; then
        set +e
        kubectl get kubevaults $CR -n $APP_NS -o jsonpath='{.status.conditions}{"\n"}'
        kubectl get csv,installplan -n $OPERATOR_NS
        kubectl get pods -A
        kubectl get events -n $APP_NS --sort-by=.lastTimestamp
        operator_logs | tail -n 100
    fi
    docker rm -f "$REGISTRY" >/dev/null 2>&1
    rm -rf "$WORKDIR"
    exit $rc
}
trap cleanup EXIT

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

condition() {
    kubectl get kubevaults $CR -n $APP_NS -o jsonpath="{.status.conditions[?(@.type=='$1')].$2}"
}

# waits for the Deployed condition to get the given reason, stops on RBAC errors
wait_release() {
    for _ in $(seq 120); do
        [ "$(condition Deployed reason)" != "$1" ] || return 0
        if condition ReleaseFailed message | grep forbidden; then
            break
        fi
        sleep 5
    done
    fail "release did not reach $1"
}

wait_available() {
    kubectl wait -n $APP_NS deployment --for=condition=Available --timeout=5m \
        -l "app.kubernetes.io/instance=$CR,app.kubernetes.io/name=$1"
}

check_forbidden() {
    # not a pipeline into grep -m: with pipefail a SIGPIPE would hide the match
    found=$(operator_logs | { grep forbidden || true; })
    [ -z "$found" ] || fail "forbidden errors in the operator log: $(head -n5 <<<"$found")"
}

# Helm does not report every delete that fails, so look for leftover objects
check_gone() {
    left=$(kubectl get "$1" -A -o name -l app.kubernetes.io/instance=$CR)
    [ -z "$left" ] || fail "$2: $left"
}

kind get kubeconfig --name "$KIND_CLUSTER" >"$KUBECONFIG"

LICENSE_FILE=$WORKDIR/license.txt
if [ -n "${BYTEBUILDERS_LICENSE_TOKEN:-}" ]; then
    cluster=$(kubectl get ns kube-system -o=jsonpath='{.metadata.uid}')
    # passed on stdin to keep the token out of the process list
    printf 'name=1gtm&email=1gtm@appscode.com&product=kubevault-enterprise&cluster=%s&tos=true&token=%s' \
        "$cluster" "$BYTEBUILDERS_LICENSE_TOKEN" |
        curl -fsS --max-time 60 --data-binary @- -o "$LICENSE_FILE" https://license-issuer.appscode.com/issue-license
    grep -q 'BEGIN CERTIFICATE' "$LICENSE_FILE" || fail "no license was issued"
    [ -z "${GITHUB_ACTIONS:-}" ] || sed '/^$/d; s/^/::add-mask::/' "$LICENSE_FILE"
else
    echo "BYTEBUILDERS_LICENSE_TOKEN is not set: skipping the check that needs a license (vault operator Available)"
fi

# the operator image, built from this checkout
helm dependency update charts/kubevault
docker build -t $OPERATOR_IMG .
kind load docker-image $OPERATOR_IMG --name "$KIND_CLUSTER"

# a throwaway registry for the bundle image
docker run -d --name "$REGISTRY" --network kind -p 127.0.0.1::5000 registry:2.8.3 >/dev/null
addr=$(docker inspect -f '{{.NetworkSettings.Networks.kind.IPAddress}}' "$REGISTRY"):5000
push_addr=$(docker port "$REGISTRY" 5000/tcp)
for node in $(kind get nodes --name "$KIND_CLUSTER"); do
    docker exec "$node" mkdir -p "/etc/containerd/certs.d/$addr"
    echo "[host.\"http://$addr\"]" | docker exec -i "$node" cp /dev/stdin "/etc/containerd/certs.d/$addr/hosts.toml"
done

# the checked in bundle, pointed at the image built above
cp -r bundle bundle.Dockerfile "$WORKDIR"
csv=$WORKDIR/bundle/manifests/kubevault-installer.clusterserviceversion.yaml
sed -i "s#image: ghcr.io/kubevault/kubevault-installer:.*#image: $OPERATOR_IMG#" "$csv"
grep -q "image: $OPERATOR_IMG" "$csv" || fail "operator image not found in the CSV"
docker build -q -f "$WORKDIR/bundle.Dockerfile" -t "$push_addr/bundle:e2e" "$WORKDIR"
docker push -q "$push_addr/bundle:e2e"

# OLM also installs cert-manager, a dependency of the bundle and required by the
# overrides in watches.yaml
"$OPERATOR_SDK" olm install --version v0.46.0 --timeout 5m
kubectl create namespace $OPERATOR_NS
"$OPERATOR_SDK" run bundle "$addr/bundle:e2e" --use-http -n $OPERATOR_NS --timeout 10m
kubectl wait -n $OPERATOR_NS deployment --all --for=condition=Available --timeout=5m

kubectl create namespace $APP_NS
kubectl create -n $APP_NS --dry-run=client -o json -f config/samples/installer_v1_kubevault.yaml >"$WORKDIR/cr.json"
if [ -s "$LICENSE_FILE" ]; then
    jq --rawfile license "$LICENSE_FILE" '.spec.global.license = $license' "$WORKDIR/cr.json" >"$WORKDIR/licensed.json"
    mv "$WORKDIR/licensed.json" "$WORKDIR/cr.json"
fi
kubectl apply -n $APP_NS --dry-run=server -f "$WORKDIR/cr.json"
kubectl apply -n $APP_NS -f "$WORKDIR/cr.json"

echo "install"
wait_release InstallSuccessful
wait_available kubevault-webhook-server
[ ! -s "$LICENSE_FILE" ] || wait_available kubevault-operator
check_forbidden
check_gone jobs,configmaps "hook objects left after install"

echo "upgrade: removes the mutating webhooks and runs the hooks again"
# the CRD requires every field of a subchart section once the section is set
patch=$(helm show values charts/kubevault-webhook-server | python3 -c '
import json, sys, yaml
values = yaml.safe_load(sys.stdin)
values["enabled"] = True
values["apiserver"]["enableMutatingWebhook"] = False
values["monitoring"]["agent"] = "prometheus.io"  # the CRD enum rejects ""
values.pop("distro", None)
print(json.dumps({"spec": {"kubevault-webhook-server": values}}))')
kubectl patch kubevaults $CR -n $APP_NS --type=merge -p "$patch"
wait_release UpgradeSuccessful
wait_available kubevault-webhook-server
check_forbidden
check_gone jobs,configmaps,mutatingwebhookconfigurations "left after upgrade"

echo "uninstall"
kubectl delete kubevaults $CR -n $APP_NS --timeout=5m
check_forbidden
check_gone jobs,configmaps,deployments,services,secrets,clusterroles,clusterrolebindings,mutatingwebhookconfigurations,validatingwebhookconfigurations "left after uninstall"

echo "PASS"

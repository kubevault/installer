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

set -x

if [ -z "${IMAGE_REGISTRY}" ]; then
    echo "IMAGE_REGISTRY is not set"
    exit 1
fi

TARBALL=${1:-}
tar -zxvf $TARBALL

CMD="./crane"

$CMD push --allow-nondistributable-artifacts --insecure images/library-busybox-1.36.tar $IMAGE_REGISTRY/busybox:1.36
$CMD push --allow-nondistributable-artifacts --insecure images/openbao-openbao-2.4.3.tar $IMAGE_REGISTRY/openbao/openbao:2.4.3
$CMD push --allow-nondistributable-artifacts --insecure images/openbao-openbao-2.6.1.tar $IMAGE_REGISTRY/openbao/openbao:2.6.1
$CMD push --allow-nondistributable-artifacts --insecure images/openbao-openbao-2.7.1.tar $IMAGE_REGISTRY/openbao/openbao:2.7.1
$CMD push --allow-nondistributable-artifacts --insecure images/appscode-images-vault-1.10.3.tar $IMAGE_REGISTRY/appscode-images/vault:1.10.3
$CMD push --allow-nondistributable-artifacts --insecure images/appscode-images-vault-1.11.5.tar $IMAGE_REGISTRY/appscode-images/vault:1.11.5
$CMD push --allow-nondistributable-artifacts --insecure images/appscode-images-vault-1.12.1.tar $IMAGE_REGISTRY/appscode-images/vault:1.12.1
$CMD push --allow-nondistributable-artifacts --insecure images/appscode-images-vault-1.13.3.tar $IMAGE_REGISTRY/appscode-images/vault:1.13.3
$CMD push --allow-nondistributable-artifacts --insecure images/appscode-images-vault-1.14.10.tar $IMAGE_REGISTRY/appscode-images/vault:1.14.10
$CMD push --allow-nondistributable-artifacts --insecure images/appscode-images-vault-1.15.6.tar $IMAGE_REGISTRY/appscode-images/vault:1.15.6
$CMD push --allow-nondistributable-artifacts --insecure images/appscode-images-vault-1.16.3.tar $IMAGE_REGISTRY/appscode-images/vault:1.16.3
$CMD push --allow-nondistributable-artifacts --insecure images/appscode-images-vault-1.17.6.tar $IMAGE_REGISTRY/appscode-images/vault:1.17.6
$CMD push --allow-nondistributable-artifacts --insecure images/appscode-images-vault-1.18.4.tar $IMAGE_REGISTRY/appscode-images/vault:1.18.4
$CMD push --allow-nondistributable-artifacts --insecure images/appscode-kubectl-nonroot-1.34.tar $IMAGE_REGISTRY/appscode/kubectl-nonroot:1.34
$CMD push --allow-nondistributable-artifacts --insecure images/kubevault-kubevault-crd-manager-v0.4.0.tar $IMAGE_REGISTRY/kubevault/kubevault-crd-manager:v0.4.0
$CMD push --allow-nondistributable-artifacts --insecure images/kubevault-vault-exporter-v0.1.1.tar $IMAGE_REGISTRY/kubevault/vault-exporter:v0.1.1
$CMD push --allow-nondistributable-artifacts --insecure images/kubevault-vault-operator-v0.28.0.tar $IMAGE_REGISTRY/kubevault/vault-operator:v0.28.0
$CMD push --allow-nondistributable-artifacts --insecure images/kubevault-vault-unsealer-v0.28.0.tar $IMAGE_REGISTRY/kubevault/vault-unsealer:v0.28.0
$CMD push --allow-nondistributable-artifacts --insecure images/sigilr-openbao-2.6.1-sigilr.1.tar $IMAGE_REGISTRY/sigilr/openbao:2.6.1-sigilr.1
$CMD push --allow-nondistributable-artifacts --insecure images/sigilr-openbao-2.6.1-sigilr.2.tar $IMAGE_REGISTRY/sigilr/openbao:2.6.1-sigilr.2
$CMD push --allow-nondistributable-artifacts --insecure images/sigilr-openbao-2.6.5-sigilr.1.tar $IMAGE_REGISTRY/sigilr/openbao:2.6.5-sigilr.1
$CMD push --allow-nondistributable-artifacts --insecure images/sigilr-openbao-2.6.5-sigilr.2.tar $IMAGE_REGISTRY/sigilr/openbao:2.6.5-sigilr.2
$CMD push --allow-nondistributable-artifacts --insecure images/sigilr-openbao-2.7.4-sigilr.0.tar $IMAGE_REGISTRY/sigilr/openbao:2.7.4-sigilr.0

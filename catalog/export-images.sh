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

mkdir -p images

OS=$(uname -o)
if [ "${OS}" = "GNU/Linux" ]; then
    OS=Linux
fi
ARCH=$(uname -m)
if [ "${ARCH}" = "aarch64" ]; then
    ARCH=arm64
fi
curl -sL "https://github.com/google/go-containerregistry/releases/latest/download/go-containerregistry_${OS}_${ARCH}.tar.gz" >/tmp/go-containerregistry.tar.gz
tar -zxvf /tmp/go-containerregistry.tar.gz -C /tmp/
mv /tmp/crane images

CMD="./images/crane"

$CMD pull --allow-nondistributable-artifacts --insecure docker.io/library/busybox:1.36 images/library-busybox-1.36.tar
$CMD pull --allow-nondistributable-artifacts --insecure docker.io/openbao/openbao:2.4.3 images/openbao-openbao-2.4.3.tar
$CMD pull --allow-nondistributable-artifacts --insecure docker.io/openbao/openbao:2.6.1 images/openbao-openbao-2.6.1.tar
$CMD pull --allow-nondistributable-artifacts --insecure docker.io/openbao/openbao:2.7.1 images/openbao-openbao-2.7.1.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/appscode-images/vault:1.10.3 images/appscode-images-vault-1.10.3.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/appscode-images/vault:1.11.5 images/appscode-images-vault-1.11.5.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/appscode-images/vault:1.12.1 images/appscode-images-vault-1.12.1.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/appscode-images/vault:1.13.3 images/appscode-images-vault-1.13.3.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/appscode-images/vault:1.14.10 images/appscode-images-vault-1.14.10.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/appscode-images/vault:1.15.6 images/appscode-images-vault-1.15.6.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/appscode-images/vault:1.16.3 images/appscode-images-vault-1.16.3.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/appscode-images/vault:1.17.6 images/appscode-images-vault-1.17.6.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/appscode-images/vault:1.18.4 images/appscode-images-vault-1.18.4.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/appscode/kubectl-nonroot:1.34 images/appscode-kubectl-nonroot-1.34.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/kubevault/kubevault-crd-manager:v0.3.0 images/kubevault-kubevault-crd-manager-v0.3.0.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/kubevault/vault-exporter:v0.1.1 images/kubevault-vault-exporter-v0.1.1.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/kubevault/vault-operator:v0.27.0 images/kubevault-vault-operator-v0.27.0.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/kubevault/vault-unsealer:v0.27.0 images/kubevault-vault-unsealer-v0.27.0.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/sigilr/openbao:2.6.1-sigilr.1 images/sigilr-openbao-2.6.1-sigilr.1.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/sigilr/openbao:2.6.1-sigilr.2 images/sigilr-openbao-2.6.1-sigilr.2.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/sigilr/openbao:2.6.5-sigilr.1 images/sigilr-openbao-2.6.5-sigilr.1.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/sigilr/openbao:2.6.5-sigilr.2 images/sigilr-openbao-2.6.5-sigilr.2.tar
$CMD pull --allow-nondistributable-artifacts --insecure ghcr.io/sigilr/openbao:2.7.4-sigilr.0 images/sigilr-openbao-2.7.4-sigilr.0.tar

tar -czvf images.tar.gz images

/*
Copyright AppsCode Inc. and Contributors

Licensed under the AppsCode Community License 1.0.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    https://github.com/appscode/licenses/raw/1.0.0/AppsCode-Community-1.0.0.md

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
*/

package v1

import (
	core "k8s.io/api/core/v1"
	metav1 "k8s.io/apimachinery/pkg/apis/meta/v1"
	"kmodules.xyz/resource-metadata/apis/shared"
)

const (
	ResourceKindKubevaultOperator = "KubevaultOperator"
	ResourceKubevaultOperator     = "kubevaultoperator"
	ResourceKubevaultOperators    = "kubevaultoperators"
)

// KubevaultOperator defines the schama for KubeVault Operator Installer.

// +k8s:deepcopy-gen:interfaces=k8s.io/apimachinery/pkg/runtime.Object

// +kubebuilder:object:root=true
// +kubebuilder:resource:path=kubevaultoperators,singular=kubevaultoperator,categories={kubevault,appscode}
type KubevaultOperator struct {
	metav1.TypeMeta   `json:",inline"`
	metav1.ObjectMeta `json:"metadata,omitempty"`
	Spec              KubevaultOperatorSpec `json:"spec,omitempty"`
}

// KubevaultOperatorSpec is the schema for kubevault-operator chart values file
type KubevaultOperatorSpec struct {
	//+optional
	NameOverride string `json:"nameOverride"`
	//+optional
	FullnameOverride string    `json:"fullnameOverride"`
	ReplicaCount     int32     `json:"replicaCount"`
	RegistryFQDN     string    `json:"registryFQDN"`
	Operator         Container `json:"operator"`
	RegisterCRDs     bool      `json:"registerCRDs"`
	// FeatureGates controls which database secret engine Role
	// controllers the operator runs. AWS, Azure, GCP, and PKI are not
	// database plugins and are always active regardless of these
	// settings.
	FeatureGates    map[string]bool `json:"featureGates"`
	ImagePullPolicy string          `json:"imagePullPolicy"`
	//+optional
	ImagePullSecrets []core.LocalObjectReference `json:"imagePullSecrets"`
	// +optional
	CriticalAddon bool `json:"criticalAddon"`
	// +optional
	PriorityClassName string `json:"priorityClassName"`
	// +optional
	LogLevel int32 `json:"logLevel"`
	// +optional
	Annotations map[string]string `json:"annotations"`
	//+optional
	PodAnnotations map[string]string `json:"podAnnotations"`
	// +optional
	NodeSelector map[string]string `json:"nodeSelector"`
	// If specified, the pod's tolerations.
	// +optional
	Tolerations []core.Toleration `json:"tolerations"`
	// If specified, the pod's scheduling constraints
	// +optional
	Affinity *core.Affinity `json:"affinity"`
	// PodSecurityContext holds pod-level security attributes and common container settings.
	// Optional: Defaults to empty.  See type description for default values of each field.
	// +optional
	PodSecurityContext *core.PodSecurityContext `json:"podSecurityContext"`
	ServiceAccount     ServiceAccountSpec       `json:"serviceAccount"`
	Apiserver          WebHookSpec              `json:"apiserver"`
	Monitoring         Monitoring               `json:"monitoring"`
	// +optional
	License string `json:"license"`
	// +optional
	LicenseSecretName string `json:"licenseSecretName"`
	// +optional
	ClusterName string `json:"clusterName"`
	// +optional
	RecommendationEngine RecommendationEngineConfig `json:"recommendationEngine"`
	// +optional
	Distro shared.DistroSpec `json:"distro"`
	// +optional
	TenantIsolation TenantIsolationConfig `json:"tenantIsolation"`
	// +optional
	DCDR DCDRConfig `json:"dcDR"`
	// +optional
	KubernetesAuth KubernetesAuthConfig `json:"kubernetesAuth"`
}

// +k8s:deepcopy-gen:interfaces=k8s.io/apimachinery/pkg/runtime.Object

// KubevaultOperatorList is a list of KubevaultOperator-s
type KubevaultOperatorList struct {
	metav1.TypeMeta `json:",inline"`
	metav1.ListMeta `json:"metadata,omitempty"`
	// Items is a list of KubevaultOperator CRD objects
	Items []KubevaultOperator `json:"items,omitempty"`
}

type RecommendationEngineConfig struct {
	RecommendationResyncPeriod                  metav1.Duration `json:"recommendationResyncPeriod"`
	GenRotateTLSRecommendationBeforeExpiryYear  int             `json:"genRotateTLSRecommendationBeforeExpiryYear"`
	GenRotateTLSRecommendationBeforeExpiryMonth int             `json:"genRotateTLSRecommendationBeforeExpiryMonth"`
	GenRotateTLSRecommendationBeforeExpiryDay   int             `json:"genRotateTLSRecommendationBeforeExpiryDay"`
}

// TenantIsolationConfig bounds the NamespaceSlice sharding used by the tenant-isolation
// feature (design/tenant-namespace-design.md §7.2, §11.4 in kubevault.dev/operator).
type TenantIsolationConfig struct {
	// MaxSpokeNamespaces is how many OpenBao namespace entries a single NamespaceSlice
	// shard holds before a spoke rolls over into the next shard.
	MaxSpokeNamespaces int `json:"maxSpokeNamespaces"`
	// MaxNamespaceSliceShards is how many NamespaceSlice shards the hub will ever track
	// for one spoke.
	MaxNamespaceSliceShards int `json:"maxNamespaceSliceShards"`
}

// DCDRConfig configures distributed (cross data center) VaultServers.
type DCDRConfig struct {
	// MarkerNamespace is the namespace of the dr-controlplane primary-DC Leases and
	// of the active-DC marker ConfigMaps.
	MarkerNamespace string `json:"markerNamespace"`
	// CoordKubeconfigSecret names a Secret, in the operator's namespace, with a
	// kubeconfig (key: kubeconfig) for the dr-controlplane's API server. Empty: the
	// hub's own API server holds the Leases and the operator reads them in-cluster.
	// +optional
	CoordKubeconfigSecret string `json:"coordKubeconfigSecret"`
}

// KubernetesAuthConfig configures the Kubernetes API server Vault reviews logins with.
type KubernetesAuthConfig struct {
	// Host is the address of the hub's Kubernetes API server that the Vault of
	// distributed VaultServers uses to review logins, reachable from pods in every
	// member cluster. Empty: the address in the hub's kube-public/cluster-info.
	// +optional
	Host string `json:"host"`
}

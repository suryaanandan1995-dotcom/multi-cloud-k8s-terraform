# Input variables for the GCP GKE module.

variable "project_id" {
  description = "GCP project ID in which to create the cluster."
  type        = string
}

variable "cluster_name" {
  description = "Name of the GKE cluster."
  type        = string
}

variable "region" {
  description = "GCP region for the regional GKE cluster."
  type        = string
  default     = "us-central1"
}

variable "kubernetes_version" {
  description = "Release channel version prefix for the control plane (e.g. 1.30)."
  type        = string
  default     = "1.30"
}

variable "node_machine_type" {
  description = "Compute Engine machine type for worker nodes."
  type        = string
  default     = "e2-standard-2"
}

variable "node_count" {
  description = "Number of nodes per zone in the default node pool."
  type        = number
  default     = 1
}

variable "node_min_count" {
  description = "Minimum nodes per zone for autoscaling."
  type        = number
  default     = 1
}

variable "node_max_count" {
  description = "Maximum nodes per zone for autoscaling."
  type        = number
  default     = 3
}

variable "labels" {
  description = "Labels applied to GKE resources."
  type        = map(string)
  default     = {}
}

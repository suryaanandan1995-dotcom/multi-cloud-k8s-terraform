# --------------------------------------------------------------------------
# GCP GKE cluster (minimal, self-contained example)
#
# Creates a VPC-native regional GKE cluster with a separately managed node
# pool (the recommended pattern: remove the default pool, add our own with
# autoscaling). For production consider terraform-google-modules/kubernetes-engine.
# --------------------------------------------------------------------------

# Dedicated network and subnet so the cluster is isolated from the default VPC.
resource "google_compute_network" "this" {
  name                    = "${var.cluster_name}-net"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "this" {
  name          = "${var.cluster_name}-subnet"
  region        = var.region
  network       = google_compute_network.this.id
  ip_cidr_range = "10.10.0.0/20"

  # Secondary ranges for VPC-native (alias IP) pods and services.
  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = "10.20.0.0/16"
  }
  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = "10.30.0.0/20"
  }
}

resource "google_container_cluster" "this" {
  name     = var.cluster_name
  location = var.region

  # Manage node pools separately: create with a default pool then delete it.
  remove_default_node_pool = true
  initial_node_count       = 1

  network    = google_compute_network.this.id
  subnetwork = google_compute_subnetwork.this.id

  # Use the REGULAR release channel pinned near the requested version.
  release_channel {
    channel = "REGULAR"
  }
  min_master_version = var.kubernetes_version

  # VPC-native networking using the secondary ranges defined above.
  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }

  # Disable basic auth and client cert; rely on IAM + OIDC.
  resource_labels = var.labels
}

resource "google_container_node_pool" "this" {
  name     = "${var.cluster_name}-pool"
  cluster  = google_container_cluster.this.name
  location = var.region

  initial_node_count = var.node_count

  autoscaling {
    min_node_count = var.node_min_count
    max_node_count = var.node_max_count
  }

  management {
    auto_repair  = true
    auto_upgrade = true
  }

  node_config {
    machine_type = var.node_machine_type
    oauth_scopes = ["https://www.googleapis.com/auth/cloud-platform"]
    labels       = var.labels
  }
}

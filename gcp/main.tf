terraform {
  required_providers {
    google-beta = { source = "hashicorp/google-beta", version = "~> 6.0" }
  }
}

provider "google-beta" {
  project = var.gcp_project
  region  = var.gcp_region
}

resource "google_compute_network" "main" {
  provider                = google-beta
  name                    = "multicloud-vpc"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "main" {
  provider      = google-beta
  name          = "multicloud-subnet"
  ip_cidr_range = var.subnet_cidr
  region        = var.gcp_region
  network       = google_compute_network.main.id
}

resource "google_compute_router" "main" {
  provider = google-beta
  name     = "multicloud-router"
  region   = var.gcp_region
  network  = google_compute_network.main.id

  bgp {
    asn = 65000
  }
}

# Partner Cross-Cloud Interconnect Transport (beta resource)
resource "google_network_connectivity_transport" "to_aws" {
  provider = google-beta
  name     = "to-aws-transport"
  region   = var.gcp_region
  network  = google_compute_network.main.id

  # Remote profile format: projects/{project}/locations/{region}/remoteTransportProfiles/aws-{aws-region}
  remote_profile = "projects/${var.gcp_project}/locations/${var.gcp_region}/remoteTransportProfiles/aws-us-west-2"

  remote_account_id        = var.aws_account_id
  provided_activation_key  = var.activation_key
  bandwidth                = "BPS_1G"
  stack_type               = "IPV4_ONLY"

  # Advertise GCP subnet to AWS
  advertised_routes = [var.subnet_cidr]
}

# VPC Network Peering to the transport's internal peering network
resource "google_compute_network_peering" "to_transport" {
  provider             = google-beta
  name                 = "to-aws-transport-peering"
  network              = google_compute_network.main.self_link
  peer_network         = google_network_connectivity_transport.to_aws.peering_network
  import_custom_routes = true
  export_custom_routes = true

  depends_on = [google_network_connectivity_transport.to_aws]
}

# Static route for AWS VPC CIDR via VGW (propagated automatically via BGP,
# but explicit route ensures reachability)
resource "google_compute_route" "to_aws" {
  provider         = google-beta
  name             = "to-aws-vpc"
  network          = google_compute_network.main.name
  dest_range       = var.aws_vpc_cidr
  next_hop_gateway = "default-internet-gateway" # replaced by BGP-learned route in practice
  priority         = 1000
}

# Firewall: allow traffic from AWS VPC
resource "google_compute_firewall" "allow_from_aws" {
  provider = google-beta
  name     = "allow-from-aws"
  network  = google_compute_network.main.name

  allow {
    protocol = "tcp"
  }
  allow {
    protocol = "icmp"
  }

  source_ranges = [var.aws_vpc_cidr]
}

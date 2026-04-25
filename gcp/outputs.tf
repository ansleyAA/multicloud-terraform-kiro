output "transport_state" {
  value = google_network_connectivity_transport.to_aws.state
}

output "peering_network" {
  value = google_network_connectivity_transport.to_aws.peering_network
}

output "gcp_subnet_cidr" {
  value = var.subnet_cidr
}

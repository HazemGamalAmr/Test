data "google_compute_network" "apigee_vpc" {
  name = var.apigee_vpc_network_name
}

resource "google_compute_global_address" "psa_extra" {
  for_each      = var.psa_extra_ranges
  name          = each.key
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = each.value
  network       = data.google_compute_network.apigee_vpc.id
}

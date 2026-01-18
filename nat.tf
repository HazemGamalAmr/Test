# Static external IP for NAT (regional)
resource "google_compute_address" "apigee_nat_ip" {
  name         = var.nat_ip_name
  region       = var.region
  address_type = "EXTERNAL"
}

# Cloud Router
resource "google_compute_router" "apigee_nat_router" {
  name    = var.nat_router_name
  region  = var.region
  network = data.google_compute_network.apigee_vpc.id
}

# Cloud NAT
resource "google_compute_router_nat" "apigee_nat" {
  name                               = var.nat_name
  router                             = google_compute_router.apigee_nat_router.name
  region                             = var.region
  nat_ip_allocate_option             = "MANUAL_ONLY"
  nat_ips                            = [google_compute_address.apigee_nat_ip.self_link]
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"

  enable_endpoint_independent_mapping = true
}

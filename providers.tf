provider "google" {
  project = var.project_id
  region  = var.region
}

# google-beta is required for service networking updates reliably
provider "google-beta" {
  project = var.project_id
  region  = var.region
}

# -----------------------------
# Create NEW Apigee Environment
# -----------------------------
resource "google_apigee_environment" "env" {
  name   = var.environment
  org_id = var.apigee_org_id

  type = "INTERMEDIATE"

  depends_on = [google_compute_global_address.psa_extra]
}

# -----------------------------
# Create NEW Apigee Instance (runtime)
# -----------------------------
resource "google_apigee_instance" "instance" {
  name     = var.instance_name
  location = var.region
  org_id   = var.apigee_org_id

  disk_encryption_key_name = var.disk_encryption_key_name

  depends_on = [
    google_compute_global_address.psa_extra,
    google_compute_router_nat.apigee_nat
  ]
}

# -----------------------------
# Attach NEW env to NEW instance
# -----------------------------
resource "google_apigee_instance_attachment" "env_attach" {
  instance_id = google_apigee_instance.instance.id
  environment = google_apigee_environment.env.name

  depends_on = [
    google_apigee_instance.instance,
    google_apigee_environment.env
  ]
}

# -----------------------------
# Create NEW Env Group (hostnames)
# -----------------------------
resource "google_apigee_envgroup" "eg" {
  name   = var.envgroup_name
  org_id = var.apigee_org_id

  # Use the same hostname that the Load Balancer certificate uses
  hostnames = [local.apigee_hostname]

  depends_on = [google_compute_global_address.apigee_lb_ip]
}

# -----------------------------
# Attach NEW env to NEW envgroup
# -----------------------------
resource "google_apigee_envgroup_attachment" "eg_attach" {
  envgroup_id = google_apigee_envgroup.eg.id
  environment = google_apigee_environment.env.name

  depends_on = [
    google_apigee_envgroup.eg,
    google_apigee_environment.env
  ]
}

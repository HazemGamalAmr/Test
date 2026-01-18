# ============================================================
# External HTTPS Load Balancer in front of Apigee (PSC NEG)
# ============================================================
# What this does:
# - Reserves a global static IP for the LB
# - Builds a nip.io hostname from that IP (so DNS works automatically)
# - Creates a Google-managed SSL certificate for that hostname
# - Creates a PSC NEG that points to Apigee's Service Attachment (tenant project)
# - Creates an EXTERNAL_MANAGED HTTPS LB that routes traffic to Apigee via PSC
# ============================================================

# -----------------------------
# 1) Global Static IP (Public)
# -----------------------------
resource "google_compute_global_address" "apigee_lb_ip" {
  name = var.lb_ip_name
}

# -----------------------------
# 2) Hostname (nip.io) derived from LB IP
# -----------------------------
locals {
  # If you want a fixed hostname, set var.custom_hostname (optional).
  # Otherwise we auto-generate:
  #   <hostname_prefix>.<LB_IP>.nip.io
  apigee_hostname = (
    var.custom_hostname != null && var.custom_hostname != ""
  ) ? var.custom_hostname : "${var.hostname_prefix}.${google_compute_global_address.apigee_lb_ip.address}.nip.io"

  # Apigee service attachment:
  # - Prefer explicit var (most reliable)
  # - Otherwise try to read from Apigee instance (if provider exposes it)
  apigee_service_attachment = (
    var.apigee_psc_service_attachment != null && var.apigee_psc_service_attachment != ""
  ) ? var.apigee_psc_service_attachment : try(google_apigee_instance.instance.service_attachment, null)
}

# -----------------------------
# 3) Managed SSL Certificate
# -----------------------------
resource "google_compute_managed_ssl_certificate" "apigee_ssl_cert" {
  name = var.lb_ssl_cert_name

  managed {
    domains = [local.apigee_hostname]
  }

  depends_on = [google_compute_global_address.apigee_lb_ip]
}

# -----------------------------
# 4) PSC NEG (Regional) -> points to Apigee Service Attachment
# -----------------------------
resource "google_compute_region_network_endpoint_group" "apigee_psc_neg" {
  name                  = var.psc_neg_name
  region                = var.psc_region
  network_endpoint_type = "PRIVATE_SERVICE_CONNECT"

  network    = data.google_compute_network.apigee_vpc.id
  subnetwork = var.psc_subnetwork_self_link

  # This must be the Apigee runtime Service Attachment URI
  psc_target_service = local.apigee_service_attachment
}

# -----------------------------
# 5) Backend Service (EXTERNAL_MANAGED) using the PSC NEG
# -----------------------------
resource "google_compute_backend_service" "apigee_backend_service" {
  name                  = var.lb_backend_service_name
  protocol              = "HTTPS"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  timeout_sec           = 30

  # Apigee PSC backend typically does not need a classic health check here.
  # If your setup requires it, we can add a health check later, but most Apigee PSC patterns omit it.
  enable_cdn = false

  log_config {
    enable      = true
    sample_rate = 1.0
  }

  backend {
    group = google_compute_region_network_endpoint_group.apigee_psc_neg.id
  }

  depends_on = [google_compute_region_network_endpoint_group.apigee_psc_neg]
}

# -----------------------------
# 6) URL Map (default route -> backend)
# -----------------------------
resource "google_compute_url_map" "apigee_url_map" {
  name            = var.lb_url_map_name
  default_service = google_compute_backend_service.apigee_backend_service.id
}

# -----------------------------
# 7) Target HTTPS Proxy
# -----------------------------
resource "google_compute_target_https_proxy" "apigee_https_proxy" {
  name             = var.lb_https_proxy_name
  url_map          = google_compute_url_map.apigee_url_map.id
  ssl_certificates = [google_compute_managed_ssl_certificate.apigee_ssl_cert.id]

  depends_on = [google_compute_managed_ssl_certificate.apigee_ssl_cert]
}

# -----------------------------
# 8) Global Forwarding Rule :443 -> HTTPS Proxy
# -----------------------------
resource "google_compute_global_forwarding_rule" "apigee_https_fwd_rule" {
  name                  = var.lb_forwarding_rule_name
  load_balancing_scheme = "EXTERNAL_MANAGED"
  ip_address            = google_compute_global_address.apigee_lb_ip.address
  port_range            = "443"
  target                = google_compute_target_https_proxy.apigee_https_proxy.id
}

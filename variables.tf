variable "project_id" {
  type = string
}

variable "region" {
  type    = string
  default = "europe-west1"
}

# IMPORTANT: must be "organizations/<PROJECT_ID>"
variable "apigee_org_id" {
  type = string
}

variable "instance_name" {
  type = string
}

variable "environment" {
  type = string
}

variable "envgroup_name" {
  type = string
}

variable "hostnames" {
  type = list(string)
}

# Optional CMEK (leave null if you don't use it)
variable "disk_encryption_key_name" {
  type    = string
  default = null
}

# ==============================
# Networking (PSA ranges)
# ==============================
variable "apigee_vpc_network_name" {
  type        = string
  description = "VPC network name used for Apigee PSA (ex: default)"
}

# Existing reserved ranges already in the project (like google-managed-services-default-22/28)
variable "psa_existing_ranges" {
  type        = list(string)
  description = "Existing PSA reserved peering range NAMES (do NOT delete these)"
}

# Extra ranges we create using Terraform (safe add, no replace)
# Example:
# {
#   "apigee-psa-range-2" = 22,
#   "apigee-psa-range-3" = 20
# }
variable "psa_extra_ranges" {
  type        = map(number)
  description = "Map of extra PSA ranges to create: name => prefix_length"
}

# =========================
# Cloud NAT variables
# =========================
variable "nat_ip_name" {
  type = string
}
variable "nat_router_name" {
  type = string
}
variable "nat_name" {
  type = string
}

# ============================================================
# Load Balancer variables (Apigee Front Door)
# ============================================================

# Names
variable "lb_ip_name" {
  type    = string
  default = "apigee-lb-ip"
}

variable "lb_ssl_cert_name" {
  type    = string
  default = "apigee-ssl-cert"
}

variable "lb_backend_service_name" {
  type    = string
  default = "apigee-backend-service"
}

variable "lb_url_map_name" {
  type    = string
  default = "apigee-url-map"
}

variable "lb_https_proxy_name" {
  type    = string
  default = "apigee-https-proxy"
}

variable "lb_forwarding_rule_name" {
  type    = string
  default = "apigee-https-forwarding-rule"
}

# Hostname generation for nip.io
variable "hostname_prefix" {
  type        = string
  description = "Prefix used to build nip.io hostname: <prefix>.<LB_IP>.nip.io"
  default     = "api-tf-test"
}

variable "custom_hostname" {
  type        = string
  description = "Optional. If set, Terraform will use this hostname instead of auto nip.io hostname."
  default     = null
}

# PSC NEG settings
variable "psc_region" {
  type        = string
  description = "Region where the PSC NEG will be created. MUST match the Apigee instance runtime region."
  default     = "europe-west1"
}

variable "psc_subnetwork_self_link" {
  type        = string
  description = "Subnetwork self_link in the PSC region (e.g. default subnet self_link)."
}

variable "psc_neg_name" {
  type    = string
  default = "apigee-psc-neg"
}

# Apigee Service Attachment (most important variable)
variable "apigee_psc_service_attachment" {
  type        = string
  description = "Apigee runtime service attachment URI (tenant project). Example: projects/<tp>/regions/<region>/serviceAttachments/<name>"
  default     = null
}

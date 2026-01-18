project_id    = "dsc2025-481213"
region        = "europe-west1"
apigee_org_id = "organizations/dsc2025-481213"

instance_name = "europe-west1-tf-test"
environment   = "pocdsc-tf-test"
envgroup_name = "pocdsc-tf-test-eg"

apigee_vpc_network_name = "default"

nat_ip_name     = "apigee-nat-ip-eu"
nat_router_name = "apigee-nat-router-eu"
nat_name        = "apigee-nat-eu"

psa_existing_ranges = [
  "google-managed-services-default-22",
  "google-managed-services-default-28"
]

psa_extra_ranges = {
  "apigee-psa-range-2" = 22
  "apigee-psa-range-3" = 20
}

# -----------------------
# Load Balancer + PSC
# -----------------------
hostname_prefix = "api-tf-test"

psc_region = "europe-west1"

# IMPORTANT: put your subnet self_link here (in europe-west1)
psc_subnetwork_self_link = "projects/dsc2025-481213/regions/europe-west1/subnetworks/default"

# Most reliable way: paste the Apigee service attachment from UI
# Example from your screenshots (change region/name):
apigee_psc_service_attachment = "projects/<APIGEE_TENANT_TP_PROJECT>/regions/europe-west1/serviceAttachments/<ATTACHMENT_NAME>"

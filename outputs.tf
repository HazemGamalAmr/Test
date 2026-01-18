output "instance_name" {
  value = google_apigee_instance.instance.name
}

output "environment" {
  value = google_apigee_environment.env.name
}

output "envgroup_name" {
  value = google_apigee_envgroup.eg.name
}

output "hostnames" {
  value = google_apigee_envgroup.eg.hostnames
}

output "psa_extra_ranges_created" {
  value = keys(google_compute_global_address.psa_extra)
}

output "lb_ip" {
  value = google_compute_global_address.apigee_lb_ip.address
}

output "apigee_hostname" {
  value = local.apigee_hostname
}

output "apigee_base_url" {
  value = "https://${local.apigee_hostname}"
}

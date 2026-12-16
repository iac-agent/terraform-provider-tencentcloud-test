provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Minimal query: only the required zone_id, optional filters/order/direction/match omitted.
data "tencentcloud_teo_acceleration_domains_1216_03" "minimal" {
  zone_id = "zone-mock0001"
}

# Query with the optional query knobs populated.
data "tencentcloud_teo_acceleration_domains_1216_03" "filtered" {
  zone_id = "zone-mock0001"
  filters = [
    {
      name   = "domain-name"
      values = ["www.example.com"]
      fuzzy  = true
    },
  ]
  order     = "created_on"
  direction = "desc"
  match     = "any"
}

output "minimal_domains_count" {
  value = length(data.tencentcloud_teo_acceleration_domains_1216_03.minimal.acceleration_domains)
}

output "filtered_domain_names" {
  value = [for d in data.tencentcloud_teo_acceleration_domains_1216_03.filtered.acceleration_domains : d.domain_name]
}

output "filtered_first_domain_status" {
  value = length(data.tencentcloud_teo_acceleration_domains_1216_03.filtered.acceleration_domains) > 0 ? data.tencentcloud_teo_acceleration_domains_1216_03.filtered.acceleration_domains[0].domain_status : ""
}

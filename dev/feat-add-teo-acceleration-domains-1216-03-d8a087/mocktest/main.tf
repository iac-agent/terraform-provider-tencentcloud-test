provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Minimal configuration: only the Required zone_id; all Optional arguments omitted.
data "tencentcloud_teo_acceleration_domains_1216_03" "minimal" {
  zone_id = var.zone_id
}

# Full configuration: Optional filters/order/direction/match populated.
data "tencentcloud_teo_acceleration_domains_1216_03" "filtered" {
  zone_id = var.zone_id
  filters = [
    {
      name   = "domain-name"
      values = var.domain_filter_values
      fuzzy  = true
    },
  ]
  order     = "created_on"
  direction = "desc"
  match     = "all"
}

output "minimal_domains_count" {
  value = length(data.tencentcloud_teo_acceleration_domains_1216_03.minimal.acceleration_domains)
}

output "filtered_filters_name" {
  value = data.tencentcloud_teo_acceleration_domains_1216_03.filtered.filters[0].name
}

output "filtered_filters_values" {
  value = data.tencentcloud_teo_acceleration_domains_1216_03.filtered.filters[0].values
}

output "filtered_domain_names" {
  value = [for d in data.tencentcloud_teo_acceleration_domains_1216_03.filtered.acceleration_domains : d.domain_name]
}

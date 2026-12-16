provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# Configuration shapes of data.tencentcloud_teo_acceleration_domains_1216_03
# (DescribeAccelerationDomains, TEO v20220901).
#
# Required: zone_id (string).
# Optional: filters (list(object) { name: string, values: list(string), fuzzy: bool }),
#           order (string), direction (string), match (string).
# Computed: id (random token, fwHelper.BuildToken()) + acceleration_domains
#           (list(object)) with zone_id, domain_name, domain_status, cname,
#           ipv6_status, identification_status, ownership_verification,
#           origin_detail, origin_protocol, http_origin_port,
#           https_origin_port, certificate, created_on, modified_on,
#           compliance_restrictions.
# ---------------------------------------------------------------------------

# Only the Required argument is supplied: every Optional argument stays unset.
data "tencentcloud_teo_acceleration_domains_1216_03" "minimal" {
  zone_id = "zone-mock121603"
}

# Literal arguments: filters (nested list of objects) + sorting / matching.
data "tencentcloud_teo_acceleration_domains_1216_03" "full" {
  zone_id   = "zone-mock121603"
  order     = "domain-name"
  direction = "asc"
  match     = "all"

  filters = [
    {
      name   = "domain-name"
      values = ["mock121603.example.com"]
      fuzzy  = false
    },
    {
      name   = "origin-type"
      values = ["IP_DOMAIN", "COS"]
    },
  ]
}

# Same arguments wired through input variables, so the list-of-string
# conversions of filters[].values go through the variable path.
data "tencentcloud_teo_acceleration_domains_1216_03" "from_vars" {
  zone_id   = var.zone_id
  order     = var.order
  direction = var.direction
  match     = var.match

  filters = [
    {
      name   = "domain-name"
      values = var.filter_values
      fuzzy  = true
    },
  ]
}

# Outputs: the projections below force Terraform to resolve the computed
# object types (acceleration_domains[].domain_name / domain_status /
# origin_detail.origin_type) at type-check time.
output "minimal_domain_count" {
  value = length(data.tencentcloud_teo_acceleration_domains_1216_03.minimal.acceleration_domains)
}

output "full_domain_names" {
  value = [for d in data.tencentcloud_teo_acceleration_domains_1216_03.full.acceleration_domains : d.domain_name]
}

output "full_domain_statuses" {
  value = [for d in data.tencentcloud_teo_acceleration_domains_1216_03.full.acceleration_domains : d.domain_status]
}

output "full_origin_types" {
  value = [for d in data.tencentcloud_teo_acceleration_domains_1216_03.full.acceleration_domains : d.origin_detail.origin_type]
}

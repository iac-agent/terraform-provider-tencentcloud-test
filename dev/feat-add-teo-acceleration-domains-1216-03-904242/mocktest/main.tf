provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# Configuration shapes of data.tencentcloud_teo_acceleration_domains_1216_03
# (DescribeAccelerationDomains, TEO v20220901).
#
# Authoritative schema:
#   id                   string       Computed (random token, fwHelper.BuildToken())
#   zone_id              string       Required
#   filters              list(object) Optional
#                                       { name string Required,
#                                         values list(string) Required,
#                                         fuzzy bool Optional }
#   order                string       Optional
#   direction            string       Optional
#   match                string       Optional
#   acceleration_domains list(object) Computed
#     zone_id, domain_name, domain_status, cname, ipv6_status,
#     identification_status, ownership_verification[...], origin_detail[...],
#     origin_protocol, http_origin_port, https_origin_port, certificate[...],
#     created_on, modified_on, compliance_restrictions[{reason, region}]
# ---------------------------------------------------------------------------

# Minimal configuration: only the Required zone_id, everything else omitted.
data "tencentcloud_teo_acceleration_domains_1216_03" "minimal" {
  zone_id = "zone-mock121603"
}

# Full configuration: filters (nested list of objects with Required name +
# Required values + Optional fuzzy) plus order / direction / match.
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

# Arguments wired through input variables, exercising the list-of-string
# conversion of filters[].values through the variable path.
data "tencentcloud_teo_acceleration_domains_1216_03" "from_vars" {
  zone_id   = var.zone_id
  order     = "created_on"
  direction = "desc"
  match     = "any"

  filters = [
    {
      name   = "domain-name"
      values = var.filter_values
      fuzzy  = true
    },
  ]
}

# Outputs: projections over the computed acceleration_domains object type
# force Terraform to resolve the nested attribute types at type-check time.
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

output "from_vars_zone_id" {
  value = data.tencentcloud_teo_acceleration_domains_1216_03.from_vars.zone_id
}

output "from_vars_filter_values" {
  value = data.tencentcloud_teo_acceleration_domains_1216_03.from_vars.filters[0].values
}

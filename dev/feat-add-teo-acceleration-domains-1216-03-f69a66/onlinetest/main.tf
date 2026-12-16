provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for tencentcloud_teo_acceleration_domains_1216_03 (teo v20220901,
# framework stack, data source only: the single Read calls
# DescribeAccelerationDomains with ZoneId / Filters (name, values, fuzzy) /
# Order / Direction / Match (Offset / Limit paging is handled internally by the
# service) and maps AccelerationDomains[] ({ zone_id, domain_name,
# domain_status, cname, ipv6_status, identification_status,
# ownership_verification, origin_detail, origin_protocol, http_origin_port,
# https_origin_port, certificate, created_on, modified_on,
# compliance_restrictions }) into state; `id` is a random token generated at
# read time (fwHelper.BuildToken()). TotalCount / Limit / Offset are not
# exposed by the provider schema.
#
# The data source is read-only, so nothing is created remotely: it only queries
# the acceleration domains of an existing EdgeOne site (zone_id) owned by the
# execution credentials. The site and its domains are never modified, deletion
# protection is not involved and terraform test has nothing to destroy, so the
# case can be destroyed completely and leaves no residue behind. No parameter
# value or credential is committed here: everything comes from variables.
# ==============================================================================

# Unfiltered query: every acceleration domain of the site (Required zone_id
# only, every Optional argument omitted).
data "tencentcloud_teo_acceleration_domains_1216_03" "all" {
  zone_id = var.zone_id
}

# Filtered query: the optional nested filters list(object{name, values, fuzzy})
# with the documented `domain-name` filter (fuzzy match) plus sorting and match
# mode arguments.
data "tencentcloud_teo_acceleration_domains_1216_03" "by_domain_name" {
  zone_id   = var.zone_id
  order     = var.order
  direction = var.direction
  match     = var.match

  filters = [
    {
      name   = "domain-name"
      values = [var.domain_name_filter]
      fuzzy  = true
    },
  ]
}

# Filtered query: the documented `origin-type` filter (exact match, fuzzy
# omitted so the Optional bool stays null).
data "tencentcloud_teo_acceleration_domains_1216_03" "by_origin_type" {
  zone_id   = var.zone_id
  order     = "created_on"
  direction = "desc"
  match     = "any"

  filters = [
    {
      name   = "origin-type"
      values = [var.origin_type_filter]
    },
  ]
}

locals {
  all_domains          = data.tencentcloud_teo_acceleration_domains_1216_03.all.acceleration_domains
  by_name_domains      = data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.acceleration_domains
  by_origin_domains    = data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.acceleration_domains
  all_domain_names     = [for d in local.all_domains : d.domain_name]
  by_name_domain_names = [for d in local.by_name_domains : d.domain_name]

  # Documented DomainStatus enumeration of DescribeAccelerationDomains.
  domain_statuses = ["online", "process", "offline", "init"]

  # Documented IPv6Status enumeration (may be null when unavailable).
  ipv6_statuses = ["follow", "on", "off"]
}

output "all_domain_names" {
  value = local.all_domain_names
}

output "all_domains_count" {
  value = length(local.all_domains)
}

output "by_domain_name_domains_count" {
  value = length(local.by_name_domains)
}

output "by_origin_type_domain_names" {
  value = [for d in local.by_origin_domains : d.domain_name]
}

output "all_datasource_id" {
  value = data.tencentcloud_teo_acceleration_domains_1216_03.all.id
}

output "by_domain_name_datasource_id" {
  value = data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.id
}

output "by_origin_type_datasource_id" {
  value = data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.id
}

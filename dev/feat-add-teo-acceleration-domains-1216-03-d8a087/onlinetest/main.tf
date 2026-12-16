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
# read time (fwHelper.BuildToken())).
#
# The data source is read-only: it creates nothing remotely and only queries the
# acceleration domains of the EdgeOne site given by `zone_id`. The site and its
# domains are never modified, deletion protection is not involved and terraform
# test teardown has nothing to destroy, so the case is fully destroyable and
# leaves no residue behind. No parameter value or credential is committed here:
# everything comes from variables.
# ==============================================================================

locals {
  # Site queried by every read below. Supplied at execution time (dependency
  # area fills TF_VAR_zone_id); the declared default is empty so terraform never
  # fails on variable binding before the case runs.
  zone_id = var.zone_id

  # Documented DomainStatus enumeration of DescribeAccelerationDomains.
  domain_statuses = ["online", "process", "offline", "init"]

  # Documented IPv6Status enumeration (nullable in the cloud response).
  ipv6_statuses = ["follow", "on", "off"]
}

# Unfiltered query: every acceleration domain of the site (Required zone_id
# only, every Optional argument omitted).
data "tencentcloud_teo_acceleration_domains_1216_03" "all" {
  zone_id = local.zone_id

  lifecycle {
    precondition {
      condition     = length(local.zone_id) > 0
      error_message = "zone_id must be provided (dependency field zone_id) with an existing EdgeOne site ID such as zone-xxxxxxxxxxxx."
    }
  }
}

locals {
  all_domains = data.tencentcloud_teo_acceleration_domains_1216_03.all.acceleration_domains

  # Representative values taken from the real (unfiltered) result so the
  # filtered queries below are driven by real cloud data instead of any
  # hard-coded parameter value.
  sample_domain_name = try(local.all_domains[0].domain_name, "")
  sample_origin_type = try(local.all_domains[0].origin_detail.origin_type, "")
  fallback_origin    = local.sample_origin_type == "" ? "IP_DOMAIN" : local.sample_origin_type
  fallback_domain    = local.sample_domain_name == "" ? "tf-agentflow-no-such-domain.invalid" : local.sample_domain_name
}

# Filtered query: the optional nested filters list(object{name, values, fuzzy})
# with the documented `domain-name` filter (fuzzy match) plus sorting and match
# mode arguments.
data "tencentcloud_teo_acceleration_domains_1216_03" "by_domain_name" {
  zone_id   = local.zone_id
  order     = "domain-name"
  direction = "asc"
  match     = "all"

  filters = [
    {
      name   = "domain-name"
      values = [local.fallback_domain]
      fuzzy  = true
    },
  ]
}

# Filtered query: the documented `origin-type` filter (exact match, fuzzy
# omitted so the Optional bool stays null).
data "tencentcloud_teo_acceleration_domains_1216_03" "by_origin_type" {
  zone_id   = local.zone_id
  order     = "created_on"
  direction = "desc"
  match     = "any"

  filters = [
    {
      name   = "origin-type"
      values = [local.fallback_origin]
    },
  ]
}

locals {
  by_name_domains      = data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.acceleration_domains
  by_origin_domains    = data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.acceleration_domains
  all_domain_names     = [for d in local.all_domains : d.domain_name]
  by_name_domain_names = [for d in local.by_name_domains : d.domain_name]
}

output "zone_id" {
  description = "Site queried by the case (echoed back from the real Read)."
  value       = local.zone_id
}

output "all_domain_names" {
  description = "Domain names returned by the unfiltered query."
  value       = local.all_domain_names
}

output "all_domains_count" {
  description = "Number of acceleration domains returned by the unfiltered query."
  value       = length(local.all_domains)
}

output "by_domain_name_domains_count" {
  description = "Number of acceleration domains returned by the domain-name fuzzy filtered query."
  value       = length(local.by_name_domains)
}

output "by_domain_name_domain_names" {
  description = "Domain names returned by the domain-name fuzzy filtered query."
  value       = local.by_name_domain_names
}

output "by_origin_type_domain_names" {
  description = "Domain names returned by the origin-type filtered query."
  value       = [for d in local.by_origin_domains : d.domain_name]
}

output "all_datasource_id" {
  description = "Random token state id generated at read time (unfiltered query)."
  value       = data.tencentcloud_teo_acceleration_domains_1216_03.all.id
}

output "by_domain_name_datasource_id" {
  description = "Random token state id generated at read time (domain-name filtered query)."
  value       = data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.id
}

output "by_origin_type_datasource_id" {
  description = "Random token state id generated at read time (origin-type filtered query)."
  value       = data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.id
}

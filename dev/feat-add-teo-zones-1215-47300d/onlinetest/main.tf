provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for tencentcloud_teo_zones_1215 (teo v2022-09-01, framework stack,
# data source only: the single Read calls DescribeZones with Offset / Limit
# paging and the optional Filters list(object{name, values, fuzzy}), then maps
# the returned Zones list into state. `id` is a random token generated at read
# time (JSON resource_id = fwHelper.BuildToken()).
#
# The data source is read-only, so nothing is created remotely: it only queries
# the EdgeOne sites owned by the execution credentials. The sites are never
# modified, deletion protection is not involved and `terraform test` has nothing
# to destroy, so the case can never leave residue behind and references no
# pre-existing cloud object by hard-coded ID.
# ==============================================================================

# Unfiltered query: no filters, i.e. "return every EdgeOne site of the account".
data "tencentcloud_teo_zones_1215" "all" {}

locals {
  # The site name used by the filtered queries: supplied at execution time, or
  # derived from the first site returned by the unfiltered query above.
  filter_name = (
    var.filter_name != null
    ? var.filter_name
    : try(data.tencentcloud_teo_zones_1215.all.zones[0].zone_name, "no-site")
  )
}

# Filtered query: site-name exact filter (fuzzy = false) on a site owned by the
# execution credentials; the nested filters list(object{name, values, fuzzy})
# argument is driven by the caller.
data "tencentcloud_teo_zones_1215" "by_name" {
  filters = [
    {
      name   = "name"
      values = [local.filter_name]
      fuzzy  = false
    },
  ]
}

# Filtered query: site-name fuzzy filter (fuzzy = true), a superset of the exact
# match above - proves the Optional fuzzy flag is wired to the cloud request.
data "tencentcloud_teo_zones_1215" "by_name_fuzzy" {
  filters = [
    {
      name   = "name"
      values = [local.filter_name]
      fuzzy  = true
    },
  ]
}

locals {
  all_zones      = data.tencentcloud_teo_zones_1215.all.zones
  name_zones     = data.tencentcloud_teo_zones_1215.by_name.zones
  fuzzy_zones    = data.tencentcloud_teo_zones_1215.by_name_fuzzy.zones
  all_zone_ids   = [for z in local.all_zones : z.zone_id]
  name_zone_ids  = [for z in local.name_zones : z.zone_id]
  fuzzy_zone_ids = [for z in local.fuzzy_zones : z.zone_id]

  # Documented status enumeration of the cloud Zone object (type / area are only
  # checked for non-empty to stay robust to values added by the cloud).
  statuses = ["active", "pending", "moved", "deactivated"]
}

output "all_zone_ids" {
  value = local.all_zone_ids
}

output "all_zone_count" {
  value = length(local.all_zones)
}

output "by_name_zone_ids" {
  value = local.name_zone_ids
}

output "by_name_zone_names" {
  value = [for z in local.name_zones : z.zone_name]
}

output "by_name_fuzzy_zone_ids" {
  value = local.fuzzy_zone_ids
}

output "all_datasource_id" {
  value = data.tencentcloud_teo_zones_1215.all.id
}

output "by_name_datasource_id" {
  value = data.tencentcloud_teo_zones_1215.by_name.id
}

output "by_name_fuzzy_datasource_id" {
  value = data.tencentcloud_teo_zones_1215.by_name_fuzzy.id
}

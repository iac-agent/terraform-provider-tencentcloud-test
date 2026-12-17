provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for tencentcloud_teo_zones_1217_01 (TEO v2022-09-01, framework
# stack, data source only). The single Read calls DescribeZones (paged
# internally with Offset / Limit = 100) forwards the optional
# Filters list(object{name, values, fuzzy}), Order and Direction, then maps the
# returned Zones list into state. The state `id` is a random token built at read
# time (JSON resource_id = fwHelper.BuildToken()).
#
# Read-only data source: nothing is created / modified / deleted in the cloud,
# `terraform test` teardown is a no-op, no pre-existing object is referenced by
# a hard-coded ID and nothing can be left behind as residue.
# ==============================================================================

# 1) Unfiltered query: no filter, order or direction => returns every site the
#    execution credentials are authorized to see.
data "tencentcloud_teo_zones_1217_01" "all" {}

locals {
  # The site name used by the filtered queries: taken from var.filter_zone_name
  # when provided, otherwise derived from the first site of the unfiltered read.
  filter_zone_name = (
    var.filter_zone_name != null
    ? var.filter_zone_name
    : try(data.tencentcloud_teo_zones_1217_01.all.zones[0].zone_name, "no-site")
  )

  # Documented status enumeration of the cloud Zone object.
  statuses = ["active", "pending", "moved", "deactivated"]
}

# 2) Exact zone-name filter (fuzzy = false) driven by the nested filters block.
data "tencentcloud_teo_zones_1217_01" "by_zone_name" {
  filters = [
    {
      name   = "zone-name"
      values = [local.filter_zone_name]
      fuzzy  = false
    },
  ]
}

# 3) Fuzzy zone-name filter (fuzzy = true): a superset of the exact match above.
data "tencentcloud_teo_zones_1217_01" "by_zone_name_fuzzy" {
  filters = [
    {
      name   = "zone-name"
      values = [local.filter_zone_name]
      fuzzy  = true
    },
  ]
}

# 4) Sorted query: order by zone-name ascending.
data "tencentcloud_teo_zones_1217_01" "sorted_asc" {
  order     = "zone-name"
  direction = "asc"
}

# 5) Sorted query: order by zone-name descending (the reverse of the above).
data "tencentcloud_teo_zones_1217_01" "sorted_desc" {
  order     = "zone-name"
  direction = "desc"
}

locals {
  all_zones            = data.tencentcloud_teo_zones_1217_01.all.zones
  by_zone_name_zones   = data.tencentcloud_teo_zones_1217_01.by_zone_name.zones
  fuzzy_zone_name_zone = data.tencentcloud_teo_zones_1217_01.by_zone_name_fuzzy.zones
  asc_zone_names       = [for z in data.tencentcloud_teo_zones_1217_01.sorted_asc.zones : z.zone_name]
  desc_zone_names      = [for z in data.tencentcloud_teo_zones_1217_01.sorted_desc.zones : z.zone_name]

  all_zone_ids        = [for z in local.all_zones : z.zone_id]
  by_zone_name_ids    = [for z in local.by_zone_name_zones : z.zone_id]
  fuzzy_zone_name_ids = [for z in local.fuzzy_zone_name_zone : z.zone_id]
}

output "all_zone_ids" {
  value = local.all_zone_ids
}

output "all_zone_count" {
  value = length(local.all_zones)
}

output "by_zone_name_zone_names" {
  value = [for z in local.by_zone_name_zones : z.zone_name]
}

output "by_zone_name_zone_ids" {
  value = local.by_zone_name_ids
}

output "by_zone_name_fuzzy_zone_ids" {
  value = local.fuzzy_zone_name_ids
}

output "asc_zone_names" {
  value = local.asc_zone_names
}

output "desc_zone_names" {
  value = local.desc_zone_names
}

output "all_datasource_id" {
  value = data.tencentcloud_teo_zones_1217_01.all.id
}

output "by_zone_name_datasource_id" {
  value = data.tencentcloud_teo_zones_1217_01.by_zone_name.id
}

output "by_zone_name_fuzzy_datasource_id" {
  value = data.tencentcloud_teo_zones_1217_01.by_zone_name_fuzzy.id
}

output "sorted_asc_datasource_id" {
  value = data.tencentcloud_teo_zones_1217_01.sorted_asc.id
}

output "sorted_desc_datasource_id" {
  value = data.tencentcloud_teo_zones_1217_01.sorted_desc.id
}

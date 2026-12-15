provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# Configurations of data.tencentcloud_teo_zones_1215 (DescribeZones).
#
# Authoritative schema:
#   filters  list(object) Optional
#     name   string        Required
#     values list(string)  Required
#     fuzzy  bool          Optional
#   id       string        Computed (random token)
#   zones    list(object)  Computed
#     id, name, original_name_servers, name_servers, status, type, paused,
#     cname_speed_up, cname_status, tags[{tag_key,tag_value}],
#     resources[{id, pay_mode, create_time, enable_time, expire_time,
#                status, sv[{key,value}], auto_renew_flag, plan_id, area}],
#     created_on, modified_on, area
# ---------------------------------------------------------------------------

# Minimal configuration: optional filters omitted.
data "tencentcloud_teo_zones_1215" "minimal" {}

# Full configuration mirroring the documented example.
data "tencentcloud_teo_zones_1215" "full" {
  filters = [
    {
      name   = "name"
      values = ["zone-mock1215.example.com"]
      fuzzy  = false
    },
  ]
}

# Query inputs wired through variables.
data "tencentcloud_teo_zones_1215" "from_vars" {
  filters = var.filters
}

output "minimal_zone_count" {
  value = length(data.tencentcloud_teo_zones_1215.minimal.zones)
}

output "full_first_zone_id" {
  value = one([for z in data.tencentcloud_teo_zones_1215.full.zones : z.id])
}

output "full_first_zone_name" {
  value = one([for z in data.tencentcloud_teo_zones_1215.full.zones : z.name])
}

output "full_resource_projections" {
  value = flatten([
    for z in data.tencentcloud_teo_zones_1215.full.zones : [
      for r in z.resources : {
        resource_id = r.id
        pay_mode    = r.pay_mode
        sv_keys     = [for sv in r.sv : sv.key]
      }
    ]
  ])
}

output "full_tag_projections" {
  value = flatten([
    for z in data.tencentcloud_teo_zones_1215.full.zones : [
      for t in z.tags : t.tag_key
    ]
  ])
}

output "from_vars_filter_values" {
  value = data.tencentcloud_teo_zones_1215.from_vars.filters[0].values
}

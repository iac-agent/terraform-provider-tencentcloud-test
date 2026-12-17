provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# Configurations of data.tencentcloud_teo_zones_1217_01 (DescribeZones).
#
# Authoritative schema:
#   filters   list(object)  Optional
#     name    string        Required
#     values  list(string)  Required
#     fuzzy   bool          Optional
#   order     string        Optional
#   direction string        Optional
#   id        string        Computed (random token)
#   zones     list(object)  Computed
#     zone_id, zone_name, alias_zone_name, area, type,
#     status, cname_status, active_status, lock_status, paused, is_fake,
#     cname_speed_up, created_on, modified_on,
#     tags[{tag_key,tag_value}],
#     resources[{id,pay_mode,create_time,enable_time,expire_time,status,
#                auto_renew_flag,plan_id,area,group,zone_number,type,
#                sv[{key,value,pack,instance_id,protection_specs}]}],
#     ns_detail{...}, cname_detail{...}, dnspod_detail{...},
#     ownership_verification{...}, original_name_servers, name_servers,
#     vanity_name_servers{...}, vanity_name_servers_ips[{name,ipv4}],
#     work_mode_infos[{config_group_type,work_mode}]
# ---------------------------------------------------------------------------

# Minimal configuration: all Optional inputs omitted.
data "tencentcloud_teo_zones_1217_01" "minimal" {}

# Full configuration with filters, order and direction.
data "tencentcloud_teo_zones_1217_01" "full" {
  filters = [
    {
      name   = "zone-name"
      values = ["mock-1217.example.com"]
      fuzzy  = false
    },
  ]
  order     = "create-time"
  direction = "desc"
}

# Query inputs wired through variables.
data "tencentcloud_teo_zones_1217_01" "from_vars" {
  filters = var.filters
}

output "minimal_zone_count" {
  value = length(data.tencentcloud_teo_zones_1217_01.minimal.zones)
}

output "full_zone_ids" {
  value = [for z in data.tencentcloud_teo_zones_1217_01.full.zones : z.zone_id]
}

output "full_zone_names" {
  value = [for z in data.tencentcloud_teo_zones_1217_01.full.zones : z.zone_name]
}

output "full_resource_projections" {
  value = flatten([
    for z in data.tencentcloud_teo_zones_1217_01.full.zones : [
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
    for z in data.tencentcloud_teo_zones_1217_01.full.zones : [
      for t in z.tags : {
        k = t.tag_key
        v = t.tag_value
      }
    ]
  ])
}

output "full_work_mode_projections" {
  value = flatten([
    for z in data.tencentcloud_teo_zones_1217_01.full.zones : [
      for w in z.work_mode_infos : {
        group = w.config_group_type
        mode  = w.work_mode
      }
    ]
  ])
}

output "from_vars_filter_values" {
  value = data.tencentcloud_teo_zones_1217_01.from_vars.filters[0].values
}

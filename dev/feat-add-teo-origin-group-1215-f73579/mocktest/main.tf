provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# Configuration shapes of data.tencentcloud_teo_origin_group_1215
# (DescribeOriginGroup, TEO v2022-09-01).
#
# Query inputs:
#   zone_id  string                        Optional
#   filters  list(object)                  Optional
#     name   string                        Required
#     values list(string)                  Required
#     fuzzy  bool                          Optional
# Computed:
#   id            string                   (random token)
#   origin_groups list(object)             { group_id, name, type,
#                                            records[{record, type, record_id,
#                                                     weight, private,
#                                                     private_parameters[{name,
#                                                                         value}]}],
#                                            references[{instance_type,
#                                                        instance_id,
#                                                        instance_name, zone_id,
#                                                        zone_name,
#                                                        alias_zone_name}],
#                                            create_time, update_time,
#                                            host_header }
# ---------------------------------------------------------------------------

# Minimal configuration: filters omitted.
data "tencentcloud_teo_origin_group_1215" "minimal" {
  zone_id = "zone-mock1215-min"
}

# Full configuration mirroring the documented example.
data "tencentcloud_teo_origin_group_1215" "full" {
  zone_id = "zone-mock1215"

  filters = [
    {
      name   = "origin-group-name"
      values = ["example-origin-group"]
      fuzzy  = false
    },
  ]
}

# Inputs wired through variables.
data "tencentcloud_teo_origin_group_1215" "from_vars" {
  zone_id = var.zone_id
  filters = var.filters
}

output "minimal_origin_group_count" {
  value = length(data.tencentcloud_teo_origin_group_1215.minimal.origin_groups)
}

output "full_first_group_id" {
  value = one([
    for g in data.tencentcloud_teo_origin_group_1215.full.origin_groups : g.group_id
  ])
}

output "full_record_projections" {
  value = flatten([
    for g in data.tencentcloud_teo_origin_group_1215.full.origin_groups : [
      for r in g.records : {
        record    = r.record
        record_id = r.record_id
        weight    = r.weight
        params    = [for p in r.private_parameters : p.name]
      }
    ]
  ])
}

output "full_reference_projections" {
  value = flatten([
    for g in data.tencentcloud_teo_origin_group_1215.full.origin_groups : [
      for ref in g.references : ref.instance_id
    ]
  ])
}

output "from_vars_zone_id" {
  value = data.tencentcloud_teo_origin_group_1215.from_vars.zone_id
}

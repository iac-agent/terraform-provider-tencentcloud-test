provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# Configuration shapes of data.tencentcloud_teo_custom_groups_1207
# (DescribeCustomGroups, TEO v20220901).
#
# Required: zone_id (zones are located by this argument).
# Optional: group_types (list of strings).
# Computed: id (random token) + custom_groups (list of objects).
# ---------------------------------------------------------------------------

# Only the Required argument is supplied: group_types stays unset, i.e. "query
# all types" server side.
data "tencentcloud_teo_custom_groups_1207" "minimal" {
  zone_id = "zone-mock1207"
}

# Literal arguments, mirroring the documented example.
data "tencentcloud_teo_custom_groups_1207" "full" {
  zone_id     = "zone-mock1207"
  group_types = ["TLSFingerprint", "UA"]
}

# Same arguments wired through input variables, so the list-of-string
# conversion of group_types goes through the variable path as well.
data "tencentcloud_teo_custom_groups_1207" "from_vars" {
  zone_id     = var.zone_id
  group_types = var.group_types
}

# Outputs: the projections below force Terraform to resolve the computed
# object types (custom_groups[].group_id, group_items[].content) at type-check
# time, which is the part of the schema a mock test can really validate.
output "minimal_custom_group_count" {
  value = length(data.tencentcloud_teo_custom_groups_1207.minimal.custom_groups)
}

output "full_group_ids" {
  value = [for g in data.tencentcloud_teo_custom_groups_1207.full.custom_groups : g.group_id]
}

output "full_group_item_contents" {
  value = flatten([
    for g in data.tencentcloud_teo_custom_groups_1207.full.custom_groups : [
      for i in g.group_items : i.content
    ]
  ])
}

provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource under test: tencentcloud_alb_zones (data source)
# (ALB v2025-10-30: DescribeZones, framework stack).
#
# DescribeZones takes no request parameter: the data source enumerates the
# availability zones of the current region, so the configuration has no input
# argument at all. It is a read-only query — nothing is created in the cloud,
# therefore terraform test teardown is a no-op and the case leaves no residue
# and references no existing cloud resource.
# ==============================================================================

data "tencentcloud_alb_zones" "all" {}

# The state id is a random token generated at read time (fwHelper.BuildToken()).
output "zones_id" {
  value = data.tencentcloud_alb_zones.all.id
}

# Projections over every leaf of the computed zones list, used by the online
# test runs to compare repeated reads and to prove the element attributes are
# readable from real cloud data.
output "zone_ids" {
  value = [for z in data.tencentcloud_alb_zones.all.zones : z.zone_id]
}

output "zone_local_names" {
  value = [for z in data.tencentcloud_alb_zones.all.zones : z.local_name]
}

output "zone_statuses" {
  value = [for z in data.tencentcloud_alb_zones.all.zones : z.zone_status]
}

output "zone_count" {
  value = length(data.tencentcloud_alb_zones.all.zones)
}

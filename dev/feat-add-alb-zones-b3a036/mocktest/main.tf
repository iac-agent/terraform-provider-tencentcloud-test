provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# DescribeZones takes no request parameters: it returns the full availability
# zone list of the current region. The data source therefore has no input
# argument at all, only the computed `zones` list
# (list of object{local_name, zone_id, zone_status}) and the computed `id`
# (random token).
data "tencentcloud_alb_zones" "all" {}

output "zones_id" {
  value = data.tencentcloud_alb_zones.all.id
}

output "zone_ids" {
  value = [for z in data.tencentcloud_alb_zones.all.zones : z.zone_id]
}

output "zone_local_names" {
  value = [for z in data.tencentcloud_alb_zones.all.zones : z.local_name]
}

output "zone_statuses" {
  value = [for z in data.tencentcloud_alb_zones.all.zones : z.zone_status]
}

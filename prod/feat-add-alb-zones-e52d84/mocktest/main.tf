provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_alb_zones: DescribeZones (alb v20251030), a pure read-only
# data source with no request parameters. The only input is the provider
# block; outputs are id (random token) and the computed zones list built from
# Response.Zones (ZoneId / LocalName / ZoneStatus).
data "tencentcloud_alb_zones" "example" {}

output "alb_zones_id" {
  value = data.tencentcloud_alb_zones.example.id
}

output "alb_zone_ids" {
  value = data.tencentcloud_alb_zones.example.zones[*].zone_id
}

output "alb_zone_count" {
  value = length(data.tencentcloud_alb_zones.example.zones)
}

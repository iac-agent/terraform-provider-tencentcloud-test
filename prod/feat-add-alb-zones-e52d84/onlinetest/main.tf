provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online tests for the tencentcloud_alb_zones data source
# (DescribeZones, alb v2025-10-30).
#
# The API is a read-only query with no request parameters and no cloud-side
# side effects, so the configuration creates nothing and `terraform test`
# leaves no residue behind. Every assert below checks values returned by the
# real DescribeZones response.
data "tencentcloud_alb_zones" "this" {}

output "alb_zones_id" {
  description = "Provider-minted random token id of the data source state."
  value       = data.tencentcloud_alb_zones.this.id
}

output "alb_zone_count" {
  description = "Number of availability zones returned by DescribeZones."
  value       = length(data.tencentcloud_alb_zones.this.zones)
}

output "alb_zone_ids" {
  description = "Sorted list of availability zone ids returned by DescribeZones."
  value = sort([
    for item in data.tencentcloud_alb_zones.this.zones :
    item.zone_id
  ])
}

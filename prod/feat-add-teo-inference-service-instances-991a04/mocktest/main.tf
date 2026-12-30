provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Minimal query: only the two required inputs (zone_id + service_id).
# Mock tests never call the real cloud API.
data "tencentcloud_teo_inference_service_instances" "minimal" {
  zone_id    = "zone-mock-0001"
  service_id = "svc-mock-0001"
}

# Full query: required inputs plus every Optional argument of
# DescribeInferenceServiceInstances exposed by the schema
# (filters nested {name, values}, sort_by, sort_order).
data "tencentcloud_teo_inference_service_instances" "full" {
  zone_id    = "zone-mock-0002"
  service_id = "svc-mock-0002"

  filters = [
    {
      name   = "Status"
      values = ["Running", "Succeeded"]
    }
  ]

  sort_by    = "CreateTime"
  sort_order = "Desc"
}

output "minimal_id" {
  value = data.tencentcloud_teo_inference_service_instances.minimal.id
}

output "minimal_instances" {
  value = data.tencentcloud_teo_inference_service_instances.minimal.instances
}

output "full_instance_count" {
  value = length(data.tencentcloud_teo_inference_service_instances.full.instances)
}

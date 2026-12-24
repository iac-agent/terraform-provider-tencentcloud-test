output "minimal_id" {
  description = "Composite id of the minimal attachment."
  value       = tencentcloud_alb_load_balancer_bandwidth_package_attachment.minimal.id
}

output "full_id" {
  description = "Composite id of the full attachment."
  value       = tencentcloud_alb_load_balancer_bandwidth_package_attachment.full.id
}

output "full_load_balancer_id" {
  description = "Load balancer id configured on the full attachment."
  value       = tencentcloud_alb_load_balancer_bandwidth_package_attachment.full.load_balancer_id
}

output "full_bandwidth_package_id" {
  description = "Bandwidth package id configured on the full attachment."
  value       = tencentcloud_alb_load_balancer_bandwidth_package_attachment.full.bandwidth_package_id
}

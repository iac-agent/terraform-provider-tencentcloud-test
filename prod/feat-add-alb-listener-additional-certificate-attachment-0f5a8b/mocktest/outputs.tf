output "minimal_id" {
  description = "Composite id of the minimal attachment."
  value       = tencentcloud_alb_listener_additional_certificate_attachment.minimal.id
}

output "full_id" {
  description = "Composite id of the full attachment."
  value       = tencentcloud_alb_listener_additional_certificate_attachment.full.id
}

output "full_load_balancer_id" {
  description = "Load balancer id configured on the full attachment."
  value       = tencentcloud_alb_listener_additional_certificate_attachment.full.load_balancer_id
}

output "full_listener_id" {
  description = "Listener id configured on the full attachment."
  value       = tencentcloud_alb_listener_additional_certificate_attachment.full.listener_id
}

output "full_certificate_id" {
  description = "Certificate id configured on the full attachment."
  value       = tencentcloud_alb_listener_additional_certificate_attachment.full.certificate_id
}

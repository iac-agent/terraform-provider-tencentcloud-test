output "scp_id" {
  description = "Composite id of the service control policy toggle."
  value       = tencentcloud_organization_enable_policy_type.scp.id
}

output "scp_organization_id" {
  description = "Organization id configured on the service control policy toggle."
  value       = tencentcloud_organization_enable_policy_type.scp.organization_id
}

output "scp_policy_type" {
  description = "Policy type configured on the service control policy toggle."
  value       = tencentcloud_organization_enable_policy_type.scp.policy_type
}

output "tag_id" {
  description = "Composite id of the tag policy toggle."
  value       = tencentcloud_organization_enable_policy_type.tag.id
}

output "tag_organization_id" {
  description = "Organization id configured on the tag policy toggle."
  value       = tencentcloud_organization_enable_policy_type.tag.organization_id
}

output "tag_policy_type" {
  description = "Policy type configured on the tag policy toggle."
  value       = tencentcloud_organization_enable_policy_type.tag.policy_type
}

output "scp_status" {
  description = "Cloud-reported Status of the service control policy toggle."
  value       = tencentcloud_organization_enable_policy_type.scp.status
}

output "scp_type" {
  description = "Cloud-reported Type of the service control policy toggle."
  value       = tencentcloud_organization_enable_policy_type.scp.type
}

output "tag_status" {
  description = "Cloud-reported Status of the tag policy toggle."
  value       = tencentcloud_organization_enable_policy_type.tag.status
}

output "tag_type" {
  description = "Cloud-reported Type of the tag policy toggle."
  value       = tencentcloud_organization_enable_policy_type.tag.type
}

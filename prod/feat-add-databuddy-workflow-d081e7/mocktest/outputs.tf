output "workflow_id" {
  description = "Composite id of the full workflow resource."
  value       = tencentcloud_databuddy_workflow.full.id
}

output "minimal_workflow_name" {
  description = "Workflow name of the minimal workflow resource."
  value       = tencentcloud_databuddy_workflow.minimal.base_info.workflow_name
}

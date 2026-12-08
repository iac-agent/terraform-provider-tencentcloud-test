provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource block(s) for the resource under test are appended below by the
# agent. Do not remove or modify the provider block above.
# ==============================================================================

# tencentcloud_alb_health_check_template
# (ALB v2025-10-30: CreateHealthCheckTemplate / DescribeHealthCheckTemplates /
#  ModifyHealthCheckTemplate / DeleteHealthCheckTemplates).
#
# The health check template is a standalone object: it references no other cloud
# resource, so nothing existing can be touched and nothing is left behind —
# `terraform test` destroys it when the last run block finishes.
#
# Every writable attribute of the provider schema is Optional (the create API
# accepts the whole template as a bag of optional fields), so the block below
# sets the full HTTP shape to exercise the field mapping on a real cloud call.
resource "tencentcloud_alb_health_check_template" "example" {
  health_check_template_name = "${var.health_check_template_name}-tfagentflow"

  health_check_protocol     = var.health_check_protocol
  health_check_port         = var.health_check_port
  health_check_interval     = var.health_check_interval
  health_check_timeout      = var.health_check_timeout
  health_check_codes        = var.health_check_codes
  health_check_host         = var.health_check_host
  health_check_path         = var.health_check_path
  health_check_method       = var.health_check_method
  health_check_http_version = var.health_check_http_version

  health_check_healthy_threshold   = var.health_check_healthy_threshold
  health_check_unhealthy_threshold = var.health_check_unhealthy_threshold

  # Tags have no in-place modify support and force a replacement, so they are
  # set once here and never touched by the update run block.
  tags = [
    {
      tag_key   = var.tag_key
      tag_value = var.tag_value
    },
  ]
}

output "health_check_template_id" {
  description = "Health check template id (hct-xxxxxxxx) returned by the real CreateHealthCheckTemplate."
  value       = tencentcloud_alb_health_check_template.example.id
}

output "health_check_template_name" {
  description = "Template name read back from the real DescribeHealthCheckTemplates."
  value       = tencentcloud_alb_health_check_template.example.health_check_template_name
}

output "health_check_template_interval" {
  description = "Health check interval read back from the real DescribeHealthCheckTemplates."
  value       = tencentcloud_alb_health_check_template.example.health_check_interval
}

provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# tencentcloud_alb_health_check_template
# (CreateHealthCheckTemplate / DescribeHealthCheckTemplates /
#  ModifyHealthCheckTemplate / DeleteHealthCheckTemplates, alb v20251030).
#
#   health_check_template_name        string  Optional+Computed
#   health_check_protocol             string  Optional+Computed
#   health_check_port                 int     Optional+Computed (0-65535)
#   health_check_interval             int     Optional+Computed (2-300)
#   health_check_timeout              int     Optional+Computed (2-60)
#   health_check_healthy_threshold    int     Optional+Computed (2-10)
#   health_check_unhealthy_threshold  int     Optional+Computed (2-10)
#   health_check_method               string  Optional+Computed (GET/HEAD)
#   health_check_path                 string  Optional+Computed
#   health_check_host                 string  Optional+Computed
#   health_check_http_version         string  Optional+Computed (HTTP1.1/HTTP1.0)
#   health_check_codes                set     Optional+Computed
#   tags                              set     Optional+Computed (create-only, replace on change)
#   id                                string  Computed (HealthCheckTemplateId, hct- prefix)
#
# The health check template is a standalone ALB resource: it references no
# other resource id (no dependencyFields). Everything is created and destroyed
# by this test — no existing resource is referenced or modified, and
# `terraform test` destroys the template (DeleteHealthCheckTemplates)
# automatically at the end. Health check templates are free of charge.
# ==============================================================================

resource "tencentcloud_alb_health_check_template" "this" {
  health_check_template_name       = var.health_check_template_name
  health_check_protocol            = var.health_check_protocol
  health_check_port                = var.health_check_port
  health_check_interval            = var.health_check_interval
  health_check_timeout             = var.health_check_timeout
  health_check_healthy_threshold   = var.health_check_healthy_threshold
  health_check_unhealthy_threshold = var.health_check_unhealthy_threshold
  health_check_method              = var.health_check_method
  health_check_path                = var.health_check_path
  health_check_host                = var.health_check_host
  health_check_http_version        = var.health_check_http_version
  health_check_codes               = var.health_check_codes

  tags = var.tags
}

output "health_check_template_id" {
  description = "Cloud-side HealthCheckTemplateId (hct- prefix) of the created template."
  value       = tencentcloud_alb_health_check_template.this.id
}

output "health_check_template_name_read_back" {
  description = "Read-back template name of the created health check template."
  value       = tencentcloud_alb_health_check_template.this.health_check_template_name
}

output "health_check_interval_read_back" {
  description = "Read-back health check interval (seconds) of the created template."
  value       = tencentcloud_alb_health_check_template.this.health_check_interval
}

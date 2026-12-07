provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Fixed `-tfagentflow` suffix so the template name can never collide with an
  # object created outside this test.
  template_name = "${var.name_prefix}-tfagentflow"

  tags = [
    {
      tag_key   = "createdBy"
      tag_value = "tf-agentflow"
    }
  ]
}

# tencentcloud_alb_health_check_template is a standalone object: it needs no
# parent resource, its state id is the `hct-` template id returned by
# CreateHealthCheckTemplate, and DeleteHealthCheckTemplates needs nothing but
# that id. So this configuration creates and (with `terraform test`) destroys
# exactly one template, leaving no residue in the account.
resource "tencentcloud_alb_health_check_template" "example" {
  health_check_template_name = local.template_name

  # Every value below is a variable and its default stays away from the API
  # defaults (HTTP1.1 / HEAD / port 0 / interval 5 / timeout 2 / thresholds 2),
  # so the read-back assertions prove the configured value was applied.
  health_check_protocol            = var.health_check_protocol
  health_check_http_version        = var.health_check_http_version
  health_check_method              = var.health_check_method
  health_check_path                = var.health_check_path
  health_check_host                = var.health_check_host
  health_check_port                = var.health_check_port
  health_check_codes               = var.health_check_codes
  health_check_interval            = var.health_check_interval
  health_check_timeout             = var.health_check_timeout
  health_check_healthy_threshold   = var.health_check_healthy_threshold
  health_check_unhealthy_threshold = var.health_check_unhealthy_threshold

  # A tags change has no in-place update path (the modify API does not accept
  # tags), so it forces a replacement; the third run below checks that.
  tags = local.tags
}

output "health_check_template_id" {
  description = "Id of the health check template created by this configuration."
  value       = tencentcloud_alb_health_check_template.example.id
}

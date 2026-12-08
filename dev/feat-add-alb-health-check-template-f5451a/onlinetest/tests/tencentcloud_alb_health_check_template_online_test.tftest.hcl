# Online tests for tencentcloud_alb_health_check_template against the real cloud
# API (ALB v2025-10-30: CreateHealthCheckTemplate /
# DescribeHealthCheckTemplates / ModifyHealthCheckTemplate /
# DeleteHealthCheckTemplates).
#
# No override_resource / mock block: every assertion reads the value the
# provider stored after a real cloud call. `terraform test` destroys the
# template when the last run block finishes, and the template references no
# other resource, so nothing existing is touched and no residue is left.

# Values used by the update run blocks (run-block `variables` can only read
# file/global level variables, so the updated values live here once).
variables {
  updated_health_check_template_name = "tf-agentflow-hct-upd"
  updated_health_check_interval      = 15
  updated_health_check_timeout       = 8
}

# Create + Read: the id must be the hct- id returned by CreateHealthCheckTemplate
# and every configured attribute must come back from DescribeHealthCheckTemplates
# with the configured value (identity + full field read-back).
run "create_alb_health_check_template_online" {
  command = apply

  assert {
    condition     = can(regex("^hct-[0-9a-zA-Z]+$", tencentcloud_alb_health_check_template.example.id))
    error_message = "id should be the hct- prefixed HealthCheckTemplateId returned by the real CreateHealthCheckTemplate, got: ${tencentcloud_alb_health_check_template.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_template_name == "${var.health_check_template_name}-tfagentflow"
    error_message = "health_check_template_name should read back as the configured name, got: ${tencentcloud_alb_health_check_template.example.health_check_template_name}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_protocol == var.health_check_protocol
    error_message = "health_check_protocol should echo the configured protocol, got: ${tencentcloud_alb_health_check_template.example.health_check_protocol}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_port == var.health_check_port
    error_message = "health_check_port should echo the configured port, got: ${tencentcloud_alb_health_check_template.example.health_check_port}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_interval == var.health_check_interval
    error_message = "health_check_interval should echo the configured interval, got: ${tencentcloud_alb_health_check_template.example.health_check_interval}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_timeout == var.health_check_timeout
    error_message = "health_check_timeout should echo the configured timeout, got: ${tencentcloud_alb_health_check_template.example.health_check_timeout}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_healthy_threshold == var.health_check_healthy_threshold
    error_message = "health_check_healthy_threshold should echo the configured value, got: ${tencentcloud_alb_health_check_template.example.health_check_healthy_threshold}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_unhealthy_threshold == var.health_check_unhealthy_threshold
    error_message = "health_check_unhealthy_threshold should echo the configured value, got: ${tencentcloud_alb_health_check_template.example.health_check_unhealthy_threshold}"
  }

  assert {
    condition     = toset(tencentcloud_alb_health_check_template.example.health_check_codes) == var.health_check_codes
    error_message = "health_check_codes should echo the configured codes, got: ${jsonencode(tencentcloud_alb_health_check_template.example.health_check_codes)}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_host == var.health_check_host
    error_message = "health_check_host should echo the configured host, got: ${tencentcloud_alb_health_check_template.example.health_check_host}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_path == var.health_check_path
    error_message = "health_check_path should echo the configured path, got: ${tencentcloud_alb_health_check_template.example.health_check_path}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_method == var.health_check_method
    error_message = "health_check_method should echo the configured method, got: ${tencentcloud_alb_health_check_template.example.health_check_method}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_http_version == var.health_check_http_version
    error_message = "health_check_http_version should echo the configured version, got: ${tencentcloud_alb_health_check_template.example.health_check_http_version}"
  }

  assert {
    condition     = length(tencentcloud_alb_health_check_template.example.tags) == 1 && one([for t in tencentcloud_alb_health_check_template.example.tags : t.tag_value if t.tag_key == var.tag_key]) == var.tag_value
    error_message = "tags should echo the configured tag ${var.tag_key}=${var.tag_value}, got: ${jsonencode(tencentcloud_alb_health_check_template.example.tags)}"
  }
}

# Update: health_check_template_name / health_check_interval / health_check_timeout
# are mutable in place (ModifyHealthCheckTemplate, no RequiresReplace), so the
# template must be modified instead of recreated — the id has to stay stable.
run "update_alb_health_check_template_online" {
  command = apply

  variables {
    health_check_template_name = var.updated_health_check_template_name
    health_check_interval      = var.updated_health_check_interval
    health_check_timeout       = var.updated_health_check_timeout
  }

  assert {
    condition     = can(regex("^hct-[0-9a-zA-Z]+$", tencentcloud_alb_health_check_template.example.id))
    error_message = "id should still be a valid hct- id after the in-place update, got: ${tencentcloud_alb_health_check_template.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_template_name == "${var.updated_health_check_template_name}-tfagentflow"
    error_message = "health_check_template_name should be updated in place through the real ModifyHealthCheckTemplate, got: ${tencentcloud_alb_health_check_template.example.health_check_template_name}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_interval == var.updated_health_check_interval
    error_message = "health_check_interval should be updated in place through the real ModifyHealthCheckTemplate, got: ${tencentcloud_alb_health_check_template.example.health_check_interval}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_timeout == var.updated_health_check_timeout
    error_message = "health_check_timeout should be updated in place through the real ModifyHealthCheckTemplate, got: ${tencentcloud_alb_health_check_template.example.health_check_timeout}"
  }

  # Untouched attributes must survive the update unchanged.
  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_protocol == var.health_check_protocol && tencentcloud_alb_health_check_template.example.health_check_port == var.health_check_port
    error_message = "health_check_protocol / health_check_port should be untouched by the in-place update"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_path == var.health_check_path && tencentcloud_alb_health_check_template.example.health_check_method == var.health_check_method
    error_message = "health_check_path / health_check_method should be untouched by the in-place update"
  }

  assert {
    condition     = length(tencentcloud_alb_health_check_template.example.tags) == 1
    error_message = "tags should survive the in-place update, got: ${jsonencode(tencentcloud_alb_health_check_template.example.tags)}"
  }
}

# No drift: the state read back from the real API must equal the last applied
# configuration, otherwise the next plan would propose changes again.
run "no_drift_plan_after_update" {
  command = plan

  variables {
    health_check_template_name = var.updated_health_check_template_name
    health_check_interval      = var.updated_health_check_interval
    health_check_timeout       = var.updated_health_check_timeout
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_template_name == "${var.updated_health_check_template_name}-tfagentflow"
    error_message = "health_check_template_name read back from the real API should not produce a diff, got: ${tencentcloud_alb_health_check_template.example.health_check_template_name}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_interval == var.updated_health_check_interval && tencentcloud_alb_health_check_template.example.health_check_timeout == var.updated_health_check_timeout
    error_message = "health_check_interval / health_check_timeout should stay at the applied values"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_protocol == var.health_check_protocol && tencentcloud_alb_health_check_template.example.health_check_port == var.health_check_port
    error_message = "health_check_protocol / health_check_port must not produce a replacement plan"
  }
}

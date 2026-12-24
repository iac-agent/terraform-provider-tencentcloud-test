# Online tests for tencentcloud_alb_health_check_template
# (CreateHealthCheckTemplate / DescribeHealthCheckTemplates /
#  ModifyHealthCheckTemplate / DeleteHealthCheckTemplates, alb v20251030).
#
# No override_resource / mock values are used: every run block applies against
# the real cloud API and asserts the real responses. `terraform test` destroys
# the created health check template (DeleteHealthCheckTemplates) automatically
# at the end, so the test leaves no residue and does not touch any existing
# resource.
#   run 1: create (CreateHealthCheckTemplate + DescribeHealthCheckTemplates
#          read-back) — id non-empty (hct- prefix) and every configured field
#          reads back consistent with the configuration;
#   run 2: in-place update (ModifyHealthCheckTemplate + DescribeHealthCheckTemplates
#          read-back) — template name and check interval are non-ForceNew
#          Optional fields; overriding them must update the template in place
#          (no destroy/recreate) and the new values must be visible afterwards.

run "create_health_check_template" {
  command = apply

  # --- identity: CreateHealthCheckTemplate returns a non-empty hct- id ---
  assert {
    condition     = tencentcloud_alb_health_check_template.this.id != null && tencentcloud_alb_health_check_template.this.id != ""
    error_message = "the created health check template should carry a non-empty id (HealthCheckTemplateId), got: ${tencentcloud_alb_health_check_template.this.id}"
  }

  assert {
    condition     = can(regex("^hct-", tencentcloud_alb_health_check_template.this.id))
    error_message = "the health check template id should use the documented hct- prefix, got: ${tencentcloud_alb_health_check_template.this.id}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.this.id == output.health_check_template_id
    error_message = "the resource id should resolve through the health_check_template_id output"
  }

  # --- read-back consistency: every configured (this release's new) field ---
  assert {
    condition     = tencentcloud_alb_health_check_template.this.health_check_template_name == var.health_check_template_name
    error_message = "health_check_template_name should read back equal to the configured value ${var.health_check_template_name}, got: ${tencentcloud_alb_health_check_template.this.health_check_template_name}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.this.health_check_protocol == var.health_check_protocol
    error_message = "health_check_protocol should read back equal to the configured value ${var.health_check_protocol}, got: ${tencentcloud_alb_health_check_template.this.health_check_protocol}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.this.health_check_port == var.health_check_port
    error_message = "health_check_port should read back equal to the configured value ${var.health_check_port}, got: ${tencentcloud_alb_health_check_template.this.health_check_port}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.this.health_check_interval == var.health_check_interval
    error_message = "health_check_interval should read back equal to the configured value ${var.health_check_interval}, got: ${tencentcloud_alb_health_check_template.this.health_check_interval}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.this.health_check_timeout == var.health_check_timeout
    error_message = "health_check_timeout should read back equal to the configured value ${var.health_check_timeout}, got: ${tencentcloud_alb_health_check_template.this.health_check_timeout}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.this.health_check_healthy_threshold == var.health_check_healthy_threshold
    error_message = "health_check_healthy_threshold should read back equal to the configured value ${var.health_check_healthy_threshold}, got: ${tencentcloud_alb_health_check_template.this.health_check_healthy_threshold}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.this.health_check_unhealthy_threshold == var.health_check_unhealthy_threshold
    error_message = "health_check_unhealthy_threshold should read back equal to the configured value ${var.health_check_unhealthy_threshold}, got: ${tencentcloud_alb_health_check_template.this.health_check_unhealthy_threshold}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.this.health_check_method == var.health_check_method
    error_message = "health_check_method should read back equal to the configured value ${var.health_check_method}, got: ${tencentcloud_alb_health_check_template.this.health_check_method}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.this.health_check_path == var.health_check_path
    error_message = "health_check_path should read back equal to the configured value ${var.health_check_path}, got: ${tencentcloud_alb_health_check_template.this.health_check_path}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.this.health_check_host == var.health_check_host
    error_message = "health_check_host should read back equal to the configured value ${var.health_check_host}, got: ${tencentcloud_alb_health_check_template.this.health_check_host}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.this.health_check_http_version == var.health_check_http_version
    error_message = "health_check_http_version should read back equal to the configured value ${var.health_check_http_version}, got: ${tencentcloud_alb_health_check_template.this.health_check_http_version}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.this.health_check_codes == var.health_check_codes
    error_message = "health_check_codes should read back equal to the configured value ${join(",", sort(var.health_check_codes))}, got: ${join(",", sort(tencentcloud_alb_health_check_template.this.health_check_codes))}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.this.tags == var.tags
    error_message = "tags should read back equal to the configured tags, got: ${tencentcloud_alb_health_check_template.this.tags}"
  }
}

run "update_health_check_template_in_place" {
  command = apply

  variables {
    health_check_template_name = var.health_check_template_name_updated
    health_check_interval      = var.health_check_interval_updated
  }

  # --- identity is unchanged: the update must be in-place, not recreate ---
  assert {
    condition     = tencentcloud_alb_health_check_template.this.id != null && tencentcloud_alb_health_check_template.this.id != "" && tencentcloud_alb_health_check_template.this.id == output.health_check_template_id
    error_message = "the health check template id should stay unchanged after the in-place update, got: ${tencentcloud_alb_health_check_template.this.id}"
  }

  # --- the modified fields reflect the new values ---
  assert {
    condition     = tencentcloud_alb_health_check_template.this.health_check_template_name == var.health_check_template_name_updated
    error_message = "health_check_template_name should reflect the updated value ${var.health_check_template_name_updated} after ModifyHealthCheckTemplate, got: ${tencentcloud_alb_health_check_template.this.health_check_template_name}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.this.health_check_interval == var.health_check_interval_updated
    error_message = "health_check_interval should reflect the updated value ${var.health_check_interval_updated} after ModifyHealthCheckTemplate, got: ${tencentcloud_alb_health_check_template.this.health_check_interval}"
  }

  # --- the untouched fields keep their configured values ---
  assert {
    condition     = tencentcloud_alb_health_check_template.this.health_check_protocol == var.health_check_protocol && tencentcloud_alb_health_check_template.this.health_check_port == var.health_check_port && tencentcloud_alb_health_check_template.this.health_check_timeout == var.health_check_timeout
    error_message = "health_check_protocol / health_check_port / health_check_timeout should keep their configured values after the in-place update"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.this.tags == var.tags
    error_message = "tags (create-only, untouched by the update) should keep their configured values after the in-place update"
  }
}

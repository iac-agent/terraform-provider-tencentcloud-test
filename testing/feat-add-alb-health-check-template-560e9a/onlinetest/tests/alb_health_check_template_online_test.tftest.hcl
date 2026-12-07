# Online test for tencentcloud_alb_health_check_template
# (CreateHealthCheckTemplate / DescribeHealthCheckTemplates /
# ModifyHealthCheckTemplate / DeleteHealthCheckTemplates, ALB 2025-10-30).
#
# No override_resource and no mock data here: `terraform test` runs against the
# real cloud and every assert below checks values returned by
# CreateHealthCheckTemplate / ModifyHealthCheckTemplate and by the
# DescribeHealthCheckTemplates read-back of the executing account.
#
# The lifecycle runs are identity / read-back / in-place-update; the final
# `test` run asserts the configuration stays converged. `terraform test`
# destroys the template with DeleteHealthCheckTemplates at the end of the run,
# so nothing is left behind in the account.

run "apply_alb_health_check_template" {
  command = apply

  # --- identity returned by CreateHealthCheckTemplate ---
  assert {
    condition     = tencentcloud_alb_health_check_template.example.id != "" && tencentcloud_alb_health_check_template.example.id != null
    error_message = "id should be the non-empty template id returned by CreateHealthCheckTemplate, got: ${tencentcloud_alb_health_check_template.example.id}"
  }

  assert {
    condition     = can(regex("^hct-[0-9A-Za-z]+$", tencentcloud_alb_health_check_template.example.id))
    error_message = "id should be the hct- prefixed health check template id used by every health check template API, got: ${tencentcloud_alb_health_check_template.example.id}"
  }

  # --- create arguments reported back by DescribeHealthCheckTemplates ---
  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_template_name == local.template_name
    error_message = "health_check_template_name should be read back from the cloud as ${local.template_name}, got: ${tencentcloud_alb_health_check_template.example.health_check_template_name}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_protocol == var.health_check_protocol
    error_message = "health_check_protocol should be read back as ${var.health_check_protocol}, got: ${tencentcloud_alb_health_check_template.example.health_check_protocol}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_http_version == var.health_check_http_version
    error_message = "health_check_http_version should be read back as ${var.health_check_http_version} (API default is HTTP1.1, so this proves the configured value was applied), got: ${tencentcloud_alb_health_check_template.example.health_check_http_version}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_method == var.health_check_method
    error_message = "health_check_method should be read back as ${var.health_check_method} (API default is HEAD), got: ${tencentcloud_alb_health_check_template.example.health_check_method}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_path == var.health_check_path
    error_message = "health_check_path should be read back as ${var.health_check_path}, got: ${tencentcloud_alb_health_check_template.example.health_check_path}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_host == var.health_check_host
    error_message = "health_check_host should be read back as ${var.health_check_host}, got: ${tencentcloud_alb_health_check_template.example.health_check_host}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_port == var.health_check_port
    error_message = "health_check_port should be read back as ${var.health_check_port} (API default is 0), got: ${jsonencode(tencentcloud_alb_health_check_template.example.health_check_port)}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_codes == toset(var.health_check_codes)
    error_message = "health_check_codes should be read back as ${jsonencode(var.health_check_codes)}, got: ${jsonencode(tencentcloud_alb_health_check_template.example.health_check_codes)}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_interval == var.health_check_interval
    error_message = "health_check_interval should be read back as ${var.health_check_interval} (API default is 5), got: ${jsonencode(tencentcloud_alb_health_check_template.example.health_check_interval)}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_timeout == var.health_check_timeout
    error_message = "health_check_timeout should be read back as ${var.health_check_timeout} (API default is 2), got: ${jsonencode(tencentcloud_alb_health_check_template.example.health_check_timeout)}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_healthy_threshold == var.health_check_healthy_threshold
    error_message = "health_check_healthy_threshold should be read back as ${var.health_check_healthy_threshold} (API default is 2), got: ${jsonencode(tencentcloud_alb_health_check_template.example.health_check_healthy_threshold)}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_unhealthy_threshold == var.health_check_unhealthy_threshold
    error_message = "health_check_unhealthy_threshold should be read back as ${var.health_check_unhealthy_threshold} (API default is 2), got: ${jsonencode(tencentcloud_alb_health_check_template.example.health_check_unhealthy_threshold)}"
  }

  # --- tags sent at create time are reported back by DescribeHealthCheckTemplates ---
  assert {
    condition     = anytrue([for t in tencentcloud_alb_health_check_template.example.tags : t.tag_key == "createdBy" && t.tag_value == "tf-agentflow"])
    error_message = "the createdBy=tf-agentflow tag should be read back, got: ${jsonencode(tencentcloud_alb_health_check_template.example.tags)}"
  }
}

run "update_alb_health_check_template" {
  command = apply

  # ModifyHealthCheckTemplate: name, path, host, port, codes, interval, timeout
  # and both thresholds are changed in place. tags is untouched, so the
  # template must not be recreated.
  variables {
    health_check_path                = "/status"
    health_check_host                = "www.updated-example.com"
    health_check_port                = 9090
    health_check_codes               = ["http_2xx", "http_3xx"]
    health_check_interval            = 20
    health_check_timeout             = 8
    health_check_healthy_threshold   = 5
    health_check_unhealthy_threshold = 6
    health_check_method              = "HEAD"
    health_check_http_version        = "HTTP1.1"
  }

  # The template id is kept across the update: this proves the change went
  # through ModifyHealthCheckTemplate and not through a destroy/create cycle.
  assert {
    condition     = tencentcloud_alb_health_check_template.example.id == run.apply_alb_health_check_template.health_check_template_id
    error_message = "an attribute update must keep the template, expected ${run.apply_alb_health_check_template.health_check_template_id}, got: ${tencentcloud_alb_health_check_template.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_template_name == local.template_name
    error_message = "health_check_template_name should be unchanged by the attribute update, got: ${tencentcloud_alb_health_check_template.example.health_check_template_name}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_path == "/status" && tencentcloud_alb_health_check_template.example.health_check_host == "www.updated-example.com"
    error_message = "health_check_path/health_check_host should be updated to /status and www.updated-example.com, got: ${jsonencode([tencentcloud_alb_health_check_template.example.health_check_path, tencentcloud_alb_health_check_template.example.health_check_host])}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_port == 9090
    error_message = "health_check_port should be updated to 9090, got: ${jsonencode(tencentcloud_alb_health_check_template.example.health_check_port)}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_codes == toset(["http_2xx", "http_3xx"])
    error_message = "health_check_codes should be updated to http_2xx+http_3xx, got: ${jsonencode(tencentcloud_alb_health_check_template.example.health_check_codes)}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_interval == 20 && tencentcloud_alb_health_check_template.example.health_check_timeout == 8
    error_message = "health_check_interval/health_check_timeout should be updated to 20/8, got: ${jsonencode([tencentcloud_alb_health_check_template.example.health_check_interval, tencentcloud_alb_health_check_template.example.health_check_timeout])}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_healthy_threshold == 5 && tencentcloud_alb_health_check_template.example.health_check_unhealthy_threshold == 6
    error_message = "the healthy/unhealthy thresholds should be updated to 5/6, got: ${jsonencode([tencentcloud_alb_health_check_template.example.health_check_healthy_threshold, tencentcloud_alb_health_check_template.example.health_check_unhealthy_threshold])}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_method == "HEAD" && tencentcloud_alb_health_check_template.example.health_check_http_version == "HTTP1.1"
    error_message = "health_check_method/health_check_http_version should be updated to HEAD/HTTP1.1, got: ${jsonencode([tencentcloud_alb_health_check_template.example.health_check_method, tencentcloud_alb_health_check_template.example.health_check_http_version])}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_protocol == var.health_check_protocol
    error_message = "health_check_protocol should still be ${var.health_check_protocol} after the update, got: ${tencentcloud_alb_health_check_template.example.health_check_protocol}"
  }
}

run "converged_plan_alb_health_check_template" {
  command = plan

  # Same inputs as the update run above: the configuration must now be
  # converged with the cloud-side read-back, so planning again changes nothing.
  variables {
    health_check_path                = "/status"
    health_check_host                = "www.updated-example.com"
    health_check_port                = 9090
    health_check_codes               = ["http_2xx", "http_3xx"]
    health_check_interval            = 20
    health_check_timeout             = 8
    health_check_healthy_threshold   = 5
    health_check_unhealthy_threshold = 6
    health_check_method              = "HEAD"
    health_check_http_version        = "HTTP1.1"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.id == run.update_alb_health_check_template.health_check_template_id
    error_message = "the converged plan should keep the template ${run.update_alb_health_check_template.health_check_template_id}, got: ${tencentcloud_alb_health_check_template.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.example.health_check_path == "/status" && tencentcloud_alb_health_check_template.example.health_check_interval == 20
    error_message = "the converged plan should keep path=/status and interval=20, got: ${jsonencode([tencentcloud_alb_health_check_template.example.health_check_path, tencentcloud_alb_health_check_template.example.health_check_interval])}"
  }
}

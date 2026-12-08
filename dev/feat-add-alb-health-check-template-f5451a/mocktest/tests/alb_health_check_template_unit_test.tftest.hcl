# Mock tests for the tencentcloud_alb_health_check_template resource
# (CreateHealthCheckTemplate / DescribeHealthCheckTemplates /
#  ModifyHealthCheckTemplate / DeleteHealthCheckTemplates, ALB v2025-10-30).
#
# Authoritative data (IACP interface tree + provider schema):
#   health_check_codes                set(string) Optional+Computed
#   health_check_healthy_threshold    number      Optional+Computed
#   health_check_host                 string      Optional+Computed
#   health_check_http_version         string      Optional+Computed
#   health_check_interval             number      Optional+Computed
#   health_check_method               string      Optional+Computed
#   health_check_path                 string      Optional+Computed
#   health_check_port                 number      Optional+Computed
#   health_check_protocol             string      Optional+Computed
#   health_check_template_name        string      Optional+Computed
#   health_check_timeout              number      Optional+Computed
#   health_check_unhealthy_threshold  number      Optional+Computed
#   tags                              set(object) Optional+Computed (+RequiresReplace)
#   id                                string      Computed (hct-xxx)
#
# override_resource replaces the resource values, so the provider Create/Read
# implementations never call the cloud API. What these runs verify is the
# schema layer (plan validates the configuration against the provider schema,
# which is where the provider really has validation power) plus the resolution
# of references/outputs and the variable interpolation path. The cloud-side
# behaviour is covered by the Go unit tests in the provider repository and by
# the online tests.
#
# Mock values are self-invented but consistent with the documented shapes: the
# id uses the documented `hct-` prefix and the echoed attributes mirror the
# configuration.

override_resource {
  target = tencentcloud_alb_health_check_template.full
  values = {
    id                               = "hct-mock0001"
    health_check_codes               = ["http_2xx"]
    health_check_healthy_threshold   = 3
    health_check_host                = "mock.example.com"
    health_check_http_version        = "HTTP1.1"
    health_check_interval            = 5
    health_check_method              = "HEAD"
    health_check_path                = "/healthz"
    health_check_port                = 80
    health_check_protocol            = "HTTP"
    health_check_template_name       = "tf-mock-hct-full"
    health_check_timeout             = 2
    health_check_unhealthy_threshold = 3
    tags = [
      {
        tag_key   = "env"
        tag_value = "mock"
      },
    ]
  }
}

override_resource {
  target = tencentcloud_alb_health_check_template.minimal
  values = {
    id                               = "hct-mock0002"
    health_check_codes               = ["http_2xx"]
    health_check_healthy_threshold   = 2
    health_check_host                = "mock.example.com"
    health_check_http_version        = "HTTP1.1"
    health_check_interval            = 5
    health_check_method              = "HEAD"
    health_check_path                = "/"
    health_check_port                = 0
    health_check_protocol            = "HTTP"
    health_check_template_name       = "tf-mock-hct-minimal"
    health_check_timeout             = 2
    health_check_unhealthy_threshold = 2
  }
}

override_resource {
  target = tencentcloud_alb_health_check_template.tcp
  values = {
    id                               = "hct-mock0003"
    health_check_interval            = 10
    health_check_port                = 9000
    health_check_protocol            = "TCP"
    health_check_template_name       = "tf-mock-hct-tcp"
    health_check_timeout             = 5
    health_check_healthy_threshold   = 2
    health_check_unhealthy_threshold = 2
  }
}

# Schema layer: the full configuration (every Optional argument set, nested
# tags object with both Required keys) must plan, and the values must come from
# the input variables unchanged.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_alb_health_check_template.full.health_check_template_name == var.health_check_template_name
    error_message = "health_check_template_name should keep the value passed through the input variable"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.full.health_check_protocol == var.health_check_protocol && tencentcloud_alb_health_check_template.full.health_check_port == var.health_check_port
    error_message = "health_check_protocol / health_check_port should keep the configured values"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.full.health_check_codes == toset(var.health_check_codes) && tencentcloud_alb_health_check_template.full.health_check_interval == var.health_check_interval && tencentcloud_alb_health_check_template.full.health_check_healthy_threshold == var.health_check_healthy_threshold
    error_message = "health_check_codes (set) / interval / healthy threshold should keep the configured values"
  }

  assert {
    condition     = length(tencentcloud_alb_health_check_template.full.tags) == 1 && one(tencentcloud_alb_health_check_template.full.tags).tag_key == var.tag_key && one(tencentcloud_alb_health_check_template.full.tags).tag_value == var.tag_value
    error_message = "the tags set should contain exactly the configured tag_key/tag_value pair"
  }
}

# Schema layer: all-Optional shape. The minimal configuration omits every
# argument but the name; the run block has no "expect_failures", so a passing
# plan proves the provider schema accepts the omitted Optional+Computed
# arguments (their values stay unknown until apply, hence no assertion on
# them here). The TCP shape omits the HTTP-only arguments and must be accepted
# as well.
run "plan_minimal_and_tcp_configurations" {
  command = plan

  assert {
    condition     = tencentcloud_alb_health_check_template.minimal.health_check_template_name == "tf-mock-hct-minimal"
    error_message = "the minimal configuration should keep its name"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.tcp.health_check_protocol == "TCP" && tencentcloud_alb_health_check_template.tcp.health_check_port == 9000
    error_message = "the TCP shape should keep its protocol and port, with the HTTP-only arguments omitted"
  }
}

# Apply + override: the full configuration is accepted end-to-end, the mocked
# id is written to state (documented `hct-` prefix) and the outputs resolve.
run "apply_full_template" {
  command = apply

  assert {
    condition     = tencentcloud_alb_health_check_template.full.id == "hct-mock0001" && startswith(tencentcloud_alb_health_check_template.full.id, "hct-")
    error_message = "id should be the mocked template id using the documented `hct-` prefix"
  }

  assert {
    condition     = output.full_id == "hct-mock0001" && output.full_name == var.health_check_template_name && output.full_protocol == var.health_check_protocol
    error_message = "outputs over the resource id / name / protocol references should resolve"
  }
}

# Apply + override: the minimal and TCP configurations are accepted, their
# mocked ids land in state and the output references resolve.
run "apply_minimal_and_tcp" {
  command = apply

  assert {
    condition     = tencentcloud_alb_health_check_template.minimal.id == "hct-mock0002" && output.minimal_id == "hct-mock0002"
    error_message = "the minimal configuration should keep its mocked id"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.tcp.id == "hct-mock0003" && output.tcp_id == "hct-mock0003" && tencentcloud_alb_health_check_template.tcp.health_check_protocol == "TCP"
    error_message = "the TCP configuration should keep its mocked id and protocol"
  }
}

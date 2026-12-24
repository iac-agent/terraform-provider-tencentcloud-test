# Mock (apply + override_resource) tests for tencentcloud_alb_health_check_template.
# In override mode the provider's Create/Read/Update/Delete do not execute;
# all mocked values are self-invented placeholders and never bypass the
# assertions. The purpose is to verify the configuration is accepted by the
# provider and that outputs / references resolve.

override_resource {
  target = tencentcloud_alb_health_check_template.full
  values = {
    id                              = "hct-mock0001"
    health_check_template_name      = "tf-alb-hct-mock-full"
    health_check_protocol           = "HTTP"
    health_check_port               = 8080
    health_check_interval           = 10
    health_check_timeout            = 5
    health_check_healthy_threshold  = 3
    health_check_unhealthy_threshold = 3
    health_check_method             = "GET"
    health_check_path               = "/healthz"
    health_check_host               = "example.com"
    health_check_http_version       = "HTTP1.1"
    health_check_codes              = ["http_1xx", "http_2xx"]
    tags = [
      {
        tag_key   = "env"
        tag_value = "mock"
      },
      {
        tag_key   = "team"
        tag_value = "iac"
      },
    ]
  }
}

override_resource {
  target = tencentcloud_alb_health_check_template.grpc
  values = {
    id                        = "hct-mock0002"
    health_check_template_name = "tf-alb-hct-mock-grpc"
    health_check_protocol     = "GRPCS"
    health_check_interval     = 2
    health_check_timeout      = 60
    health_check_path         = "/grpc.health.v1.Health/Check"
    health_check_codes        = ["20", "0-99"]
  }
}

override_resource {
  target = tencentcloud_alb_health_check_template.minimal
  values = {
    id = "hct-mock0003"
  }
}

run "create_health_check_template_full" {
  command = apply

  assert {
    condition     = tencentcloud_alb_health_check_template.full.id == "hct-mock0001" && output.full_id == "hct-mock0001"
    error_message = "mocked HealthCheckTemplateId (hct- prefix) should become the resource id and resolve through the output"
  }

  assert {
    condition     = output.full_template_name == "tf-alb-hct-mock-full" && tencentcloud_alb_health_check_template.full.health_check_port == 8080 && tencentcloud_alb_health_check_template.full.health_check_protocol == "HTTP"
    error_message = "full configuration attributes should keep their configured values in state and resolve through the output"
  }
}

run "create_health_check_template_minimal" {
  command = apply

  assert {
    condition     = tencentcloud_alb_health_check_template.minimal.id == "hct-mock0003" && output.minimal_id == "hct-mock0003"
    error_message = "minimal (all Optional omitted) configuration should apply and its mocked id should resolve through the output"
  }
}

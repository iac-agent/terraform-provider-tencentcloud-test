# Schema-level (plan) tests for tencentcloud_alb_health_check_template
# (alb v20251030). This file contains no override_resource block: the value
# under test is the provider schema itself, i.e. that the configurations are
# accepted and kept by the provider during plan (plan-time schema validation
# is the part of mock tests with real checking power over the provider).

run "plan_full_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_alb_health_check_template.full.health_check_template_name == "tf-alb-hct-mock-full" && tencentcloud_alb_health_check_template.full.health_check_protocol == "HTTP" && tencentcloud_alb_health_check_template.full.health_check_method == "GET" && tencentcloud_alb_health_check_template.full.health_check_path == "/healthz" && tencentcloud_alb_health_check_template.full.health_check_host == "example.com" && tencentcloud_alb_health_check_template.full.health_check_http_version == "HTTP1.1"
    error_message = "plan should keep the configured string Optional arguments (name/protocol/method/path/host/http_version)"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.full.health_check_port == 8080 && tencentcloud_alb_health_check_template.full.health_check_interval == 10 && tencentcloud_alb_health_check_template.full.health_check_timeout == 5 && tencentcloud_alb_health_check_template.full.health_check_healthy_threshold == 3 && tencentcloud_alb_health_check_template.full.health_check_unhealthy_threshold == 3
    error_message = "plan should keep the configured numeric Optional arguments (port/interval/timeout/thresholds)"
  }

  assert {
    condition     = length(tencentcloud_alb_health_check_template.full.health_check_codes) == 2 && length(tencentcloud_alb_health_check_template.full.tags) == 2
    error_message = "plan should keep the configured health_check_codes set and tags set"
  }
}

run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = length(keys(tencentcloud_alb_health_check_template.minimal)) > 0
    error_message = "a resource with every Optional argument omitted should still plan successfully (no Missing required argument)"
  }
}

run "plan_grpc_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_alb_health_check_template.grpc.health_check_protocol == "GRPCS" && tencentcloud_alb_health_check_template.grpc.health_check_interval == 2 && tencentcloud_alb_health_check_template.grpc.health_check_timeout == 60 && tencentcloud_alb_health_check_template.grpc.health_check_path == "/grpc.health.v1.Health/Check"
    error_message = "plan should accept the GRPCS-style alternative configuration values"
  }

  assert {
    condition     = length(tencentcloud_alb_health_check_template.grpc.health_check_codes) == 2
    error_message = "plan should accept numeric/range GRPC health check codes in the health_check_codes set"
  }
}

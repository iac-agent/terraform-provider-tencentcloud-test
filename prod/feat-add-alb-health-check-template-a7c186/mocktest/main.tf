provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource blocks for tencentcloud_alb_health_check_template
# (CreateHealthCheckTemplate / DescribeHealthCheckTemplates /
#  ModifyHealthCheckTemplate / DeleteHealthCheckTemplates, alb v20251030).
#
# Schema per the authoritative resource data — every top-level attribute is
# Optional+Computed (no top-level Required argument); the resource state id is
# the HealthCheckTemplateId (hct- prefix) returned by CreateHealthCheckTemplate:
#   health_check_template_name        string   Optional+Computed
#   health_check_protocol             string   Optional+Computed
#   health_check_port                 int      Optional+Computed (0-65535)
#   health_check_interval             int      Optional+Computed (2-300)
#   health_check_timeout              int      Optional+Computed (2-60)
#   health_check_healthy_threshold    int      Optional+Computed (2-10)
#   health_check_unhealthy_threshold  int      Optional+Computed (2-10)
#   health_check_method               string   Optional+Computed (GET/HEAD)
#   health_check_path                 string   Optional+Computed
#   health_check_host                 string   Optional+Computed
#   health_check_http_version         string   Optional+Computed (HTTP1.1/HTTP1.0)
#   health_check_codes                set      Optional+Computed (http_Nxx or grpc codes)
#   tags                              set(object({tag_key, tag_value}), nested Required)
#   id                                string   Computed
#
# Mock tests never reach the real cloud API.
# ==============================================================================

# Full HTTP-style configuration: every Optional attribute set.
resource "tencentcloud_alb_health_check_template" "full" {
  health_check_template_name       = "tf-alb-hct-mock-full"
  health_check_protocol             = "HTTP"
  health_check_port                 = 8080
  health_check_interval             = 10
  health_check_timeout              = 5
  health_check_healthy_threshold    = 3
  health_check_unhealthy_threshold  = 3
  health_check_method               = "GET"
  health_check_path                 = "/healthz"
  health_check_host                 = "example.com"
  health_check_http_version         = "HTTP1.1"
  health_check_codes                = ["http_1xx", "http_2xx"]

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

# GRPC-style configuration: exercises the other documented value sets
# (GRPC protocol, numeric/range health check status codes).
resource "tencentcloud_alb_health_check_template" "grpc" {
  health_check_template_name = "tf-alb-hct-mock-grpc"
  health_check_protocol      = "GRPCS"
  health_check_interval      = 2
  health_check_timeout       = 60
  health_check_path          = "/grpc.health.v1.Health/Check"
  health_check_codes         = ["20", "0-99"]
}

# Minimal configuration: every attribute is Optional, so an empty resource
# block must be accepted by the provider schema.
resource "tencentcloud_alb_health_check_template" "minimal" {}

output "full_id" {
  value = tencentcloud_alb_health_check_template.full.id
}

output "full_template_name" {
  value = tencentcloud_alb_health_check_template.full.health_check_template_name
}

output "grpc_id" {
  value = tencentcloud_alb_health_check_template.grpc.id
}

output "minimal_id" {
  value = tencentcloud_alb_health_check_template.minimal.id
}

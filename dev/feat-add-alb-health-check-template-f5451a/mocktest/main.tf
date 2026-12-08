provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# Configuration shapes of resource.tencentcloud_alb_health_check_template
# (CreateHealthCheckTemplate / DescribeHealthCheckTemplates /
#  ModifyHealthCheckTemplate / DeleteHealthCheckTemplates, ALB v2025-10-30).
#
# Authoritative data (IACP interface tree + provider schema):
#   health_check_codes                set(string) Optional+Computed
#   health_check_healthy_threshold    number      Optional+Computed  (2-10)
#   health_check_host                 string      Optional+Computed
#   health_check_http_version         string      Optional+Computed  (HTTP1.1/HTTP1.0)
#   health_check_interval             number      Optional+Computed  (2-300)
#   health_check_method               string      Optional+Computed  (GET/HEAD)
#   health_check_path                 string      Optional+Computed
#   health_check_port                 number      Optional+Computed  (0-65535)
#   health_check_protocol             string      Optional+Computed  (HTTP/HTTPS/TCP/GRPC/GRPCS)
#   health_check_template_name        string      Optional+Computed
#   health_check_timeout              number      Optional+Computed  (2-60)
#   health_check_unhealthy_threshold  number      Optional+Computed  (2-10)
#   tags                              set(object) Optional+Computed  (+ RequiresReplace)
#     tag_key   string Required
#     tag_value string Required
#   id                                string      Computed           (hct-xxx)
#
# Every writable attribute is Optional (Create accepts the whole template as a
# set of optional fields), so there is no Required top-level argument and no
# "Missing required argument" negative case to build.
# ---------------------------------------------------------------------------

# Full configuration: every writable argument comes from input variables so
# the variable interpolation path is exercised.
resource "tencentcloud_alb_health_check_template" "full" {
  health_check_codes               = var.health_check_codes
  health_check_healthy_threshold   = var.health_check_healthy_threshold
  health_check_host                = var.health_check_host
  health_check_http_version        = "HTTP1.1"
  health_check_interval            = var.health_check_interval
  health_check_method              = "HEAD"
  health_check_path                = "/healthz"
  health_check_port                = var.health_check_port
  health_check_protocol            = var.health_check_protocol
  health_check_template_name       = var.health_check_template_name
  health_check_timeout             = var.health_check_timeout
  health_check_unhealthy_threshold = var.health_check_unhealthy_threshold

  tags = [
    {
      tag_key   = var.tag_key
      tag_value = var.tag_value
    },
  ]
}

# Minimal configuration: only the name is set, every other Optional argument is
# omitted (the provider lets the cloud fill in its defaults).
resource "tencentcloud_alb_health_check_template" "minimal" {
  health_check_template_name = "tf-mock-hct-minimal"
}

# TCP shape: the HTTP-only arguments (method / path / host / http version) are
# omitted and codes are omitted too, which is the valid TCP form.
resource "tencentcloud_alb_health_check_template" "tcp" {
  health_check_template_name       = var.tcp_template_name
  health_check_protocol            = "TCP"
  health_check_port                = 9000
  health_check_interval            = 10
  health_check_timeout             = 5
  health_check_healthy_threshold   = 2
  health_check_unhealthy_threshold = 2
}

output "full_id" {
  description = "Template id of the full configuration."
  value       = tencentcloud_alb_health_check_template.full.id
}

output "full_name" {
  description = "Configured template name of the full configuration."
  value       = tencentcloud_alb_health_check_template.full.health_check_template_name
}

output "full_protocol" {
  description = "Configured protocol of the full configuration."
  value       = tencentcloud_alb_health_check_template.full.health_check_protocol
}

output "minimal_id" {
  description = "Template id of the minimal configuration."
  value       = tencentcloud_alb_health_check_template.minimal.id
}

output "tcp_id" {
  description = "Template id of the TCP configuration."
  value       = tencentcloud_alb_health_check_template.tcp.id
}

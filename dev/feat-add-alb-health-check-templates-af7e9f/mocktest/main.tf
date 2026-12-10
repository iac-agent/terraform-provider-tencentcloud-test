provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# tencentcloud_alb_health_check_templates
# (DescribeHealthCheckTemplates, ALB v2025-10-30, read-only query).
#
# Authoritative shape (IACP interface tree + provider schema):
#   filters                    list(object) Optional  -> element: name (Required string),
#                                                       values (Required list(string))
#   health_check_template_ids  list(string) Optional
#   health_check_templates     list(object) Computed  -> create_time (string),
#       health_check_codes (list(string)), health_check_healthy_threshold (number),
#       health_check_host (string), health_check_http_version (string),
#       health_check_interval (number), health_check_method (string),
#       health_check_path (string), health_check_port (number),
#       health_check_protocol (string), health_check_template_id (string),
#       health_check_template_name (string), health_check_timeout (number),
#       health_check_unhealthy_threshold (number), modify_time (string),
#       tags (list(object) -> tag_key, tag_value)
#   id                         Computed (random token, fwHelper.BuildToken())
#
# Both configurable arguments are Optional, so there is no Required argument
# and no "Missing required argument" negative case to build.
# ---------------------------------------------------------------------------

# No query argument at all: full enumeration of the region's templates.
data "tencentcloud_alb_health_check_templates" "all" {}

# HealthCheckTemplateName filter, values coming from a variable so the
# list(object) argument is exercised through interpolation.
data "tencentcloud_alb_health_check_templates" "by_name" {
  filters = [
    {
      name   = "HealthCheckTemplateName"
      values = [var.filter_template_name]
    },
  ]
}

# HealthCheckProtocol filter plus an id list query.
data "tencentcloud_alb_health_check_templates" "by_protocol_and_ids" {
  filters = [
    {
      name   = "HealthCheckProtocol"
      values = ["HTTP", "TCP"]
    },
  ]

  health_check_template_ids = var.template_ids
}

# Only the id list argument.
data "tencentcloud_alb_health_check_templates" "by_ids_only" {
  health_check_template_ids = var.template_ids
}

output "all_id" {
  description = "Random-token id of the unfiltered data source."
  value       = data.tencentcloud_alb_health_check_templates.all.id
}

output "by_name_id" {
  description = "Random-token id of the name-filtered data source."
  value       = data.tencentcloud_alb_health_check_templates.by_name.id
}

output "template_ids" {
  description = "Projection over health_check_templates[].health_check_template_id."
  value       = [for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates : t.health_check_template_id]
}

output "template_names" {
  description = "Projection over health_check_templates[].health_check_template_name."
  value       = [for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates : t.health_check_template_name]
}

output "template_protocols" {
  description = "Projection over health_check_templates[].health_check_protocol."
  value       = [for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates : t.health_check_protocol]
}

output "template_numeric_params" {
  description = "Projection over the numeric health check parameters of every template."
  value = [
    for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates : {
      interval            = t.health_check_interval
      timeout             = t.health_check_timeout
      port                = t.health_check_port
      healthy_threshold   = t.health_check_healthy_threshold
      unhealthy_threshold = t.health_check_unhealthy_threshold
    }
  ]
}

output "template_codes" {
  description = "Projection over the nested list attribute health_check_codes."
  value       = [for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates : length(t.health_check_codes)]
}

output "template_tag_pairs" {
  description = "Projection over the nested-nested tags list (tag_key / tag_value)."
  value = flatten([
    for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates : [
      for tg in t.tags : "${tg.tag_key}=${tg.tag_value}"
    ]
  ])
}

output "template_timestamps" {
  description = "Projection over create_time / modify_time / http version / method / path / host."
  value = [
    for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates : {
      create_time  = t.create_time
      modify_time  = t.modify_time
      http_version = t.health_check_http_version
      method       = t.health_check_method
      path         = t.health_check_path
      host         = t.health_check_host
    }
  ]
}

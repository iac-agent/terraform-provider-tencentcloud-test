provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Data source under test: tencentcloud_alb_health_check_templates
# (ALB v2025-10-30: DescribeHealthCheckTemplates, framework stack).
#
# Read-only list query. Both configurable arguments are Optional:
#   filters                    list(object{ name (Required string),
#                                             values (Required list(string)) })
#   health_check_template_ids  list(string)
# Computed outputs:
#   id                         random token generated at read time
#                              (fwHelper.BuildToken())
#   health_check_templates     list(object) with the 16 leaf attributes below.
#
# Nothing is created in the cloud, so `terraform test` teardown is a no-op and
# the case leaves no residue. The two query arguments target template(s) the
# caller passes in through variables (docs example shape); the unfiltered list
# query is covered by a query that passes no argument at all.
# ==============================================================================

# 1) Full enumeration of the region's health check templates (both arguments
#    omitted — proves the Optional shape plans and reads against the real API).
data "tencentcloud_alb_health_check_templates" "all" {}

# 2) filters[].name = HealthCheckTemplateName: filter by template name. The
#    value comes from a variable so the list(object) argument goes through
#    interpolation instead of a literal.
data "tencentcloud_alb_health_check_templates" "by_name" {
  filters = [
    {
      name   = "HealthCheckTemplateName"
      values = [var.health_check_template_name]
    },
  ]
}

# 3) health_check_template_ids: exact lookup by template id.
data "tencentcloud_alb_health_check_templates" "by_ids" {
  health_check_template_ids = [var.health_check_template_id]
}

# ---- ids: random token generated at read time -------------------------------
output "id_all" {
  description = "Random-token id of the unfiltered data source."
  value       = data.tencentcloud_alb_health_check_templates.all.id
}

output "id_by_name" {
  description = "Random-token id of the HealthCheckTemplateName filtered data source."
  value       = data.tencentcloud_alb_health_check_templates.by_name.id
}

output "id_by_ids" {
  description = "Random-token id of the HealthCheckTemplateIds queried data source."
  value       = data.tencentcloud_alb_health_check_templates.by_ids.id
}

# ---- projections over the computed health_check_templates list --------------
output "all_template_ids" {
  description = "Projection over health_check_templates[].health_check_template_id."
  value       = [for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates : t.health_check_template_id]
}

output "all_template_names" {
  description = "Projection over health_check_templates[].health_check_template_name."
  value       = [for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates : t.health_check_template_name]
}

output "by_name_template_names" {
  description = "Projection over health_check_templates[].health_check_template_name of the name-filtered query."
  value       = [for t in data.tencentcloud_alb_health_check_templates.by_name.health_check_templates : t.health_check_template_name]
}

output "by_ids_template_ids" {
  description = "Projection over health_check_templates[].health_check_template_id of the id-queried data source."
  value       = [for t in data.tencentcloud_alb_health_check_templates.by_ids.health_check_templates : t.health_check_template_id]
}

output "by_ids_template_names" {
  description = "Projection over health_check_templates[].health_check_template_name of the id-queried data source."
  value       = [for t in data.tencentcloud_alb_health_check_templates.by_ids.health_check_templates : t.health_check_template_name]
}

output "all_template_protocols" {
  description = "Projection over health_check_templates[].health_check_protocol."
  value       = [for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates : t.health_check_protocol]
}

output "all_template_numeric_params" {
  description = "Projection over the numeric health check parameters (interval / timeout / port / thresholds)."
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

output "all_template_codes" {
  description = "Projection over the nested list attribute health_check_codes."
  value       = [for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates : t.health_check_codes]
}

output "all_template_tag_pairs" {
  description = "Projection over the nested-nested tags list (tag_key / tag_value)."
  value = flatten([
    for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates : [
      for tg in t.tags : "${tg.tag_key}=${tg.tag_value}"
    ]
  ])
}

output "all_template_timestamps" {
  description = "Projection over create_time / modify_time / host / path / method / http version."
  value = [
    for t in data.tencentcloud_alb_health_check_templates.all.health_check_templates : {
      create_time  = t.create_time
      modify_time  = t.modify_time
      host         = t.health_check_host
      path         = t.health_check_path
      method       = t.health_check_method
      http_version = t.health_check_http_version
    }
  ]
}

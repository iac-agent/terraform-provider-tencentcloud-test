provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Data source under test: tencentcloud_alb_health_check_templates
# (ALB v2025-10-30: DescribeHealthCheckTemplates, framework stack).
#
# Read-only list query — nothing is created or modified in the cloud, so
# `terraform test` teardown is a no-op and the case leaves no residue.
#
# Configurable arguments (both Optional):
#   filters                    list(object{ name (Required string),
#                                             values (Required list[string]) })
#                              — Name supports HealthCheckTemplateName,
#                                HealthCheckProtocol and tag filtering.
#   health_check_template_ids  list(string) — exact lookup, hct-xxxx ids.
# Computed:
#   id                         random token generated at read time
#                              (fwHelper.BuildToken())
#   health_check_templates     list(object) with the 16 leaf attributes below.
#
# All filter values come from plain execution-time variables (protocol name) or
# from the data source's own unfiltered read (template name / id taken from
# `all`), so the configuration hard-codes no template and never references a
# resource owned by someone else.
# ==============================================================================

# 1) no query argument at all: full enumeration of the region's templates. It is
#    also the source of the name / id values used by the filtered queries.
data "tencentcloud_alb_health_check_templates" "all" {}

locals {
  # try() keeps the configuration valid when the region has no template; the run
  # blocks assert the enumeration is non-empty, so an empty answer fails there
  # with a readable message instead of a null-attribute error.
  sample = try(data.tencentcloud_alb_health_check_templates.all.health_check_templates[0], null)

  sample_name = try(local.sample.health_check_template_name, "tf-agentflow-no-template")
  sample_id   = try(local.sample.health_check_template_id, "hct-0000000000")
}

# 2) filters[].name = HealthCheckTemplateName — filter by template name. The
#    value is read back from the unfiltered query, so the filter is guaranteed
#    to hit at least one existing template.
data "tencentcloud_alb_health_check_templates" "by_name" {
  filters = [
    {
      name   = "HealthCheckTemplateName"
      values = [local.sample_name]
    },
  ]
}

# 3) filters[].name = HealthCheckProtocol — filter by protocol; the value is an
#    execution-time business parameter (protocol names are cloud constants).
data "tencentcloud_alb_health_check_templates" "by_protocol" {
  filters = [
    {
      name   = "HealthCheckProtocol"
      values = [var.health_check_protocol_filter]
    },
  ]
}

# 4) health_check_template_ids — exact lookup by id, id taken from the
#    unfiltered query.
data "tencentcloud_alb_health_check_templates" "by_ids" {
  health_check_template_ids = [local.sample_id]
}

# ---- ids: random token generated at read time -------------------------------
output "id_all" {
  description = "Random-token id of the unfiltered data source."
  value       = data.tencentcloud_alb_health_check_templates.all.id
}

output "id_by_name" {
  description = "Random-token id of the name-filtered data source."
  value       = data.tencentcloud_alb_health_check_templates.by_name.id
}

output "id_by_protocol" {
  description = "Random-token id of the protocol-filtered data source."
  value       = data.tencentcloud_alb_health_check_templates.by_protocol.id
}

output "id_by_ids" {
  description = "Random-token id of the HealthCheckTemplateIds queried data source."
  value       = data.tencentcloud_alb_health_check_templates.by_ids.id
}

# ---- filter inputs, exposed so the tests can compare against them -----------
output "filter_template_name" {
  description = "Effective HealthCheckTemplateName filter value (read back from the unfiltered query)."
  value       = local.sample_name
}

output "filter_template_id" {
  description = "Effective health_check_template_ids value (read back from the unfiltered query)."
  value       = local.sample_id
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

output "by_name_template_names" {
  description = "Projection over health_check_templates[].health_check_template_name of the name-filtered query."
  value       = [for t in data.tencentcloud_alb_health_check_templates.by_name.health_check_templates : t.health_check_template_name]
}

output "by_protocol_template_protocols" {
  description = "Projection over health_check_templates[].health_check_protocol of the protocol-filtered query."
  value       = [for t in data.tencentcloud_alb_health_check_templates.by_protocol.health_check_templates : t.health_check_protocol]
}

output "by_protocol_template_names" {
  description = "Projection over health_check_templates[].health_check_template_name of the protocol-filtered query."
  value       = [for t in data.tencentcloud_alb_health_check_templates.by_protocol.health_check_templates : t.health_check_template_name]
}

output "by_ids_template_ids" {
  description = "Projection over health_check_templates[].health_check_template_id of the id-queried data source."
  value       = [for t in data.tencentcloud_alb_health_check_templates.by_ids.health_check_templates : t.health_check_template_id]
}

output "by_ids_template_names" {
  description = "Projection over health_check_templates[].health_check_template_name of the id-queried data source."
  value       = [for t in data.tencentcloud_alb_health_check_templates.by_ids.health_check_templates : t.health_check_template_name]
}

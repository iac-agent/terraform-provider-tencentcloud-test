provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# Configuration shapes of resource.tencentcloud_teo_function_1208
# (CreateFunction / DescribeFunctions / ModifyFunction / DeleteFunction,
#  TEO v2022-09-01).
#
# Authoritative data (IACP interface tree + provider schema):
#   zone_id  string Required   (+ RequiresReplace)
#   name     string Required   (+ RequiresReplace)
#   content  string Required
#   remark   string Optional
#   id       string Computed   (format `zone_id#function_id`)
#   timeouts { create, update } Optional block
# ---------------------------------------------------------------------------

# Full configuration: every writable argument comes from input variables so
# the variable interpolation path is exercised.
resource "tencentcloud_teo_function_1208" "full" {
  zone_id = var.zone_id
  name    = var.function_name
  content = var.function_content
  remark  = var.function_remark
}

# Minimal configuration: the Optional `remark` is omitted.
resource "tencentcloud_teo_function_1208" "minimal" {
  zone_id = var.zone_id
  name    = "tf-mock-fn-minimal"
  content = var.function_content
}

# The optional `timeouts` block is accepted with custom create/update values
# (the provider resolves them before calling the write API).
resource "tencentcloud_teo_function_1208" "with_timeouts" {
  zone_id = var.zone_id
  name    = "tf-mock-fn-timeouts"
  content = var.function_content
  remark  = "function with custom timeouts"

  timeouts {
    create = "20m"
    update = "15m"
  }
}

output "full_id" {
  description = "Composite id (`zone_id#function_id`) of the full configuration."
  value       = tencentcloud_teo_function_1208.full.id
}

output "full_zone_id" {
  description = "Configured zone_id of the full configuration."
  value       = tencentcloud_teo_function_1208.full.zone_id
}

output "full_name" {
  description = "Configured function name of the full configuration."
  value       = tencentcloud_teo_function_1208.full.name
}

output "minimal_remark" {
  description = "remark of the minimal configuration (null when omitted)."
  value       = tencentcloud_teo_function_1208.minimal.remark
}

output "with_timeouts_id" {
  description = "Composite id of the configuration using a custom timeouts block."
  value       = tencentcloud_teo_function_1208.with_timeouts.id
}

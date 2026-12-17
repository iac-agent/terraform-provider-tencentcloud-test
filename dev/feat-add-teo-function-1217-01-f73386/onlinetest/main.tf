provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for tencentcloud_teo_function_1217_01 (teo v20220901, framework
# stack: CreateFunction -> FunctionId, DescribeFunctions read back,
# ModifyFunction on content/remark change, DeleteFunction on destroy).
#
# Authoritative schema:
#   zone_id     string  Required, RequiresReplace
#   name        string  Required, RequiresReplace
#   content     string  Required (mutable, ModifyFunction)
#   remark      string  Optional+Computed (mutable, ModifyFunction)
#   id          string  Computed  (`zone_id#function_id`)
#   function_id string  Computed
#
# Everything is created through this module: the only pre-existing cloud object
# referenced is the EdgeOne site (var.zone_id) that hosts the function - a site
# requires a purchased plan and is never modified or deleted here. No other
# existing resource is touched, deletion protection is not involved and
# `terraform test` destroys the function at the end, so the case leaves nothing
# behind and the function itself is free of charge.
# ==============================================================================

locals {
  # The update step must change content/remark in place while `name` and
  # `zone_id` stay identical (both are immutable). The name therefore comes
  # from a variable and the update marker is a deterministic string.
  updated_content = "${var.function_content}\n// updated by terraform online test"
  updated_remark  = "${var.function_remark} (v2)"

  content = var.simulate_update ? local.updated_content : var.function_content
  remark  = var.simulate_update ? local.updated_remark : var.function_remark
}

resource "tencentcloud_teo_function_1217_01" "example-tfagentflow" {
  zone_id = var.zone_id
  name    = var.function_name
  content = local.content
  remark  = local.remark

  lifecycle {
    precondition {
      condition     = length(trimspace(var.zone_id)) > 0
      error_message = "zone_id must be provided (dependency field zone_id) with an existing EdgeOne site ID such as zone-xxxxxxxxxxxx."
    }

    precondition {
      condition     = length(trimspace(var.function_name)) > 0
      error_message = "function_name must be provided (lowercase letters, digits and hyphens, 1-30 characters, unique inside the site)."
    }

    precondition {
      condition     = length(trimspace(var.function_content)) > 0
      error_message = "function_content must be provided with the JavaScript body of the edge function."
    }
  }
}

output "resource_id" {
  description = "Composite resource id (zone_id#function_id) held in state."
  value       = tencentcloud_teo_function_1217_01.example-tfagentflow.id
}

output "function_id" {
  description = "Function id returned by the real CreateFunction."
  value       = tencentcloud_teo_function_1217_01.example-tfagentflow.function_id
}

output "zone_id" {
  description = "Zone id carried by the resource state."
  value       = tencentcloud_teo_function_1217_01.example-tfagentflow.zone_id
}

output "function_name" {
  description = "Function name read back from the real DescribeFunctions."
  value       = tencentcloud_teo_function_1217_01.example-tfagentflow.name
}

output "content" {
  description = "Function content read back from the real DescribeFunctions."
  value       = tencentcloud_teo_function_1217_01.example-tfagentflow.content
}

output "remark" {
  description = "Function remark read back from the real DescribeFunctions."
  value       = tencentcloud_teo_function_1217_01.example-tfagentflow.remark
}

provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for tencentcloud_teo_function_1208 (teo v20220901, framework
# stack: CreateFunction -> FunctionId, DescribeFunctions read back,
# ModifyFunction on content/remark change, DeleteFunction on destroy).
#
# Everything is created through this module: the only pre-existing cloud object
# referenced is the EdgeOne site (zone_id) that hosts the function - a site
# cannot be created by a function test and it is never modified or deleted
# here. No other existing resource is touched, deletion protection is not
# involved and `terraform test` destroys the function at the end, so the case
# leaves nothing behind.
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

resource "tencentcloud_teo_function_1208" "example-tfagentflow" {
  zone_id = var.zone_id
  name    = var.function_name
  content = local.content
  remark  = local.remark

  timeouts {
    create = "10m"
    update = "10m"
  }
}

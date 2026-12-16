provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for tencentcloud_teo_functions_1215_01 (teo v2022-09-01, framework
# stack, data source only). The single Read calls DescribeFunctions with
# ZoneId / FunctionIds / Filters (Offset / Limit paging handled internally by
# the provider) and maps Functions[].{FunctionId, ZoneId, Name, Remark,
# Content, Domain, DomainComplianceRestrictions[], CreateTime, UpdateTime} into
# state; `id` is a random token generated at read time
# (JSON resource_id = fwHelper.BuildToken()).
#
# The data source is read-only, so the case creates its own edge function
# (tencentcloud_teo_function) inside the given site to have a known cloud object
# to query back. The function is destroyed by `terraform test` at teardown (no
# deletion protection involved), so nothing is left behind; the site supplied
# via var.zone_id is only a container and is never modified or deleted.
# ==============================================================================

locals {
  # remark is Optional and not ForceNew (ModifyFunction), so the second run
  # block overrides it to exercise the in-place update path while the immutable
  # name / zone_id stay stable.
  remark = var.simulate_update ? "${var.function_remark} (v2)" : var.function_remark
}

resource "tencentcloud_teo_function" "example-tfagentflow" {
  zone_id = var.zone_id
  name    = var.function_name
  content = var.function_content
  remark  = local.remark
}

# Unfiltered query: only the Required zone_id is set, i.e. "return every edge
# function of this site". depends_on makes the read happen after the function
# above exists, so the freshly created function is part of the result.
data "tencentcloud_teo_functions_1215_01" "all" {
  zone_id = var.zone_id

  depends_on = [tencentcloud_teo_function.example-tfagentflow]
}

# Filtered query by function_ids: must return exactly the function created above.
data "tencentcloud_teo_functions_1215_01" "by_ids" {
  zone_id      = var.zone_id
  function_ids = [tencentcloud_teo_function.example-tfagentflow.function_id]

  depends_on = [tencentcloud_teo_function.example-tfagentflow]
}

# Filtered query by name (fuzzy match on function name): the created function
# must be returned.
data "tencentcloud_teo_functions_1215_01" "by_name" {
  zone_id = var.zone_id

  filters = [
    {
      name   = "name"
      values = [var.function_name]
    },
  ]

  depends_on = [tencentcloud_teo_function.example-tfagentflow]
}

locals {
  all_functions    = data.tencentcloud_teo_functions_1215_01.all.functions
  id_functions     = data.tencentcloud_teo_functions_1215_01.by_ids.functions
  name_functions   = data.tencentcloud_teo_functions_1215_01.by_name.functions
  created_function = tencentcloud_teo_function.example-tfagentflow
  found_in_all     = [for f in local.all_functions : f if f.function_id == tencentcloud_teo_function.example-tfagentflow.function_id]
  found_in_name    = [for f in local.name_functions : f if f.function_id == tencentcloud_teo_function.example-tfagentflow.function_id]
}

output "all_function_ids" {
  value = [for f in local.all_functions : f.function_id]
}

output "by_ids_function_ids" {
  value = [for f in local.id_functions : f.function_id]
}

output "by_name_function_ids" {
  value = [for f in local.name_functions : f.function_id]
}

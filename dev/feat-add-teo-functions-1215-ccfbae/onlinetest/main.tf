provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for tencentcloud_teo_functions_1215 (teo v20220901, framework
# stack, data source only). The single Read calls DescribeFunctions with
# ZoneId / FunctionIds / Filters (Offset / Limit paging is handled internally
# by the service) and maps TotalCount + Functions[].{FunctionId, ZoneId, Name,
# Remark, Content, Domain, DomainComplianceRestrictions[], CreateTime,
# UpdateTime} into state; `id` is a random token generated at read time.
#
# The data source is read-only, so nothing is created remotely: it only queries
# the edge functions of an existing EdgeOne site (zone_id) owned by the
# execution credentials. The site is never modified or deleted, deletion
# protection is not involved and the case can be destroyed completely.
# ==============================================================================

# Unfiltered query: every function of the site (required zone_id only).
data "tencentcloud_teo_functions_1215" "all" {
  zone_id = var.zone_id
}

# Filtered query: the optional Filters argument, fuzzy match on function name.
data "tencentcloud_teo_functions_1215" "by_name" {
  zone_id = var.zone_id

  filters = [
    {
      name   = "name"
      values = [var.function_name_keyword]
    },
  ]
}

output "all_function_ids" {
  value = [for f in data.tencentcloud_teo_functions_1215.all.functions : f.function_id]
}

output "by_name_function_ids" {
  value = [for f in data.tencentcloud_teo_functions_1215.by_name.functions : f.function_id]
}

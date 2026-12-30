provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online tests for the tencentcloud_teo_inference_service_instances data source
# (DescribeInferenceServiceInstances, teo v20220901, framework data source).
#
# The data source is read-only: it queries the inference service instances of
# an existing TEO inference service (Required: zone_id + service_id; Optional:
# filters = list of { name, values } with documented filter name `Status`,
# sort_by = CreateTime, sort_order = Asc|Desc). Offset / Limit paging is handled
# inside the provider service loop and TotalCount is intentionally not exposed.
# `id` is a random token generated at read time (fwHelper.BuildToken()).
#
# Nothing is created remotely: the only pre-existing cloud objects referenced
# are the TEO zone and inference service given by var.zone_id / var.service_id
# (dependency fields zone_id / service_id, injected as TF_VAR_zone_id /
# TF_VAR_service_id from the "01 执行前置" dependency area). They are only
# queried, never modified or deleted, so the cases are fully destroyable and
# leave no residue behind.
# ==============================================================================

locals {
  # Queried TEO zone / inference service. Supplied at execution time from the
  # dependency area (__dep__zone_id / __dep__service_id -> TF_VAR_*), never
  # hard-coded.
  zone_id    = var.zone_id
  service_id = var.service_id
}

# Case 1 - unfiltered query: only the two Required arguments are set, every
# Optional argument (filters / sort_by / sort_order) is omitted.
data "tencentcloud_teo_inference_service_instances" "all" {
  zone_id    = local.zone_id
  service_id = local.service_id

  lifecycle {
    precondition {
      condition     = length(trimspace(local.zone_id)) > 0
      error_message = "zone_id must be provided (dependency field zone_id) with an existing TEO zone ID such as zone-2fupw9gzme."
    }

    precondition {
      condition     = length(trimspace(local.service_id)) > 0
      error_message = "service_id must be provided (dependency field service_id) with an existing TEO inference service ID under that zone."
    }
  }
}

# Case 2 - filtered query: the documented `Status` filter with a single value.
data "tencentcloud_teo_inference_service_instances" "by_status" {
  zone_id    = local.zone_id
  service_id = local.service_id

  filters = [
    {
      name   = "Status"
      values = [var.filter_status]
    },
  ]
}

# Case 3 - sorted query: the documented sort_by / sort_order arguments set.
data "tencentcloud_teo_inference_service_instances" "sorted" {
  zone_id    = local.zone_id
  service_id = local.service_id

  sort_by    = var.sort_by
  sort_order = var.sort_order
}

output "all_datasource_id" {
  description = "Random token id generated for the unfiltered data source read."
  value       = data.tencentcloud_teo_inference_service_instances.all.id
}

output "all_instances" {
  description = "Instance list returned by the unfiltered query."
  value       = data.tencentcloud_teo_inference_service_instances.all.instances
}

output "all_instance_ids" {
  description = "Instance ids returned by the unfiltered query."
  value       = [for i in data.tencentcloud_teo_inference_service_instances.all.instances : i.instance_id]
}

output "by_status_instances" {
  description = "Instance list returned by the Status-filtered query."
  value       = data.tencentcloud_teo_inference_service_instances.by_status.instances
}

output "sorted_instances" {
  description = "Instance list returned by the sorted query."
  value       = data.tencentcloud_teo_inference_service_instances.sorted.instances
}

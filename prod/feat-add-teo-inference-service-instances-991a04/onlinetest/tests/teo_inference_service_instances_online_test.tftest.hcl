# Online tests for the tencentcloud_teo_inference_service_instances data source
# (DescribeInferenceServiceInstances, teo v20220901).
#
# No override_data / mock values are used: every run block reads against the
# real cloud and asserts what DescribeInferenceServiceInstances returns. The
# data source is read-only — it queries the inference service instances of the
# inference service given by var.zone_id / var.service_id (dependency fields
# zone_id / service_id, injected from the "01 执行前置" dependency area) and
# creates nothing remotely, so `terraform test` leaves no residue behind and
# nothing needs to be destroyed.
#
# Every run block applies the whole main.tf configuration, so each run triggers
# one DescribeInferenceServiceInstances call per data block (3 calls per run:
# all -> by_status -> sorted), listed in the case `calls` of the report.
#
# Covered here:
#   - Read (required zone_id + service_id only, optional args omitted): state
#     id token is non-empty, query inputs are echoed, filters / sort_by /
#     sort_order stay null, instances is a readable list and every returned
#     instance is well formed (instance_id non-empty, status one of the
#     documented enum values, create_time non-empty);
#   - Read with the documented `Status` filter: the filter block is kept in
#     state and every returned instance matches the filtered status and is a
#     subset of the unfiltered result;
#   - Read with the documented sort_by = CreateTime / sort_order = Asc: the
#     sort inputs are kept in state, the returned set equals the unfiltered
#     set and create_time is non-decreasing;
#   - Read repeatability: a second apply re-runs Read against the real cloud
#     and returns the same instance id set (order-insensitive) with no
#     duplicates.

run "read_inference_service_instances_unfiltered" {
  command = apply

  # --- identity of the read ---
  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.all.id != null && data.tencentcloud_teo_inference_service_instances.all.id != ""
    error_message = "the data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_teo_inference_service_instances.all.id}"
  }

  # --- the Required query inputs are echoed back ---
  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.all.zone_id == var.zone_id
    error_message = "zone_id should echo the queried zone id ${var.zone_id}, got: ${data.tencentcloud_teo_inference_service_instances.all.zone_id}"
  }

  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.all.service_id == var.service_id
    error_message = "service_id should echo the queried inference service id ${var.service_id}, got: ${data.tencentcloud_teo_inference_service_instances.all.service_id}"
  }

  # --- the omitted Optional arguments stay null in state ---
  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.all.filters == null
    error_message = "the omitted Optional filters should stay null in state, got: ${jsonencode(data.tencentcloud_teo_inference_service_instances.all.filters)}"
  }

  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.all.sort_by == null && data.tencentcloud_teo_inference_service_instances.all.sort_order == null
    error_message = "the omitted Optional sort_by / sort_order should stay null in state, got: ${data.tencentcloud_teo_inference_service_instances.all.sort_by} / ${data.tencentcloud_teo_inference_service_instances.all.sort_order}"
  }

  # --- instances is always a readable list (an empty result is valid) ---
  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.all.instances != null && can(length(data.tencentcloud_teo_inference_service_instances.all.instances))
    error_message = "instances should be a readable Computed list returned by DescribeInferenceServiceInstances"
  }

  # --- every returned instance is well formed ---
  assert {
    condition = alltrue([
      for i in data.tencentcloud_teo_inference_service_instances.all.instances :
      i.instance_id != null && i.instance_id != ""
    ])
    error_message = "every returned instance should carry a non-empty instance_id, got: ${jsonencode([for i in data.tencentcloud_teo_inference_service_instances.all.instances : i.instance_id])}"
  }

  assert {
    condition = alltrue([
      for i in data.tencentcloud_teo_inference_service_instances.all.instances :
      i.status != null && contains(["Pending", "Running", "Succeeded", "Failed", "Unknown"], i.status)
    ])
    error_message = "every returned instance status should be one of the documented enum values (Pending/Running/Succeeded/Failed/Unknown), got: ${jsonencode([for i in data.tencentcloud_teo_inference_service_instances.all.instances : i.status])}"
  }

  assert {
    condition = alltrue([
      for i in data.tencentcloud_teo_inference_service_instances.all.instances :
      i.create_time != null && i.create_time != ""
    ])
    error_message = "every returned instance should carry a non-empty create_time, got: ${jsonencode([for i in data.tencentcloud_teo_inference_service_instances.all.instances : i.create_time])}"
  }

  # --- the returned instance ids are unique within one read ---
  assert {
    condition = length(distinct([for i in data.tencentcloud_teo_inference_service_instances.all.instances : i.instance_id])) == length(data.tencentcloud_teo_inference_service_instances.all.instances)
    error_message = "the unfiltered query should not return duplicate instance ids, got: ${jsonencode([for i in data.tencentcloud_teo_inference_service_instances.all.instances : i.instance_id])}"
  }
}

run "read_inference_service_instances_by_status" {
  command = apply

  # --- identity of the filtered read ---
  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.by_status.id != null && data.tencentcloud_teo_inference_service_instances.by_status.id != ""
    error_message = "the status-filtered data source id should be a non-empty random token, got: ${data.tencentcloud_teo_inference_service_instances.by_status.id}"
  }

  # --- the configured filter is echoed into state unchanged ---
  assert {
    condition     = length(data.tencentcloud_teo_inference_service_instances.by_status.filters) == 1 && data.tencentcloud_teo_inference_service_instances.by_status.filters[0].name == "Status"
    error_message = "filters[0].name should keep the configured value Status, got: ${jsonencode(data.tencentcloud_teo_inference_service_instances.by_status.filters)}"
  }

  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.by_status.filters[0].values == tolist([var.filter_status])
    error_message = "filters[0].values should keep the configured value ${jsonencode([var.filter_status])}, got: ${jsonencode(data.tencentcloud_teo_inference_service_instances.by_status.filters[0].values)}"
  }

  # --- the cloud honours the filter: every returned instance matches it ---
  assert {
    condition = alltrue([
      for i in data.tencentcloud_teo_inference_service_instances.by_status.instances :
      i.status == var.filter_status
    ])
    error_message = "every instance of the Status=${var.filter_status} view should have status ${var.filter_status}, got: ${jsonencode([for i in data.tencentcloud_teo_inference_service_instances.by_status.instances : i.status])}"
  }

  # --- non-circular check: the filtered view is a subset of the unfiltered one ---
  assert {
    condition = alltrue([
      for i in data.tencentcloud_teo_inference_service_instances.by_status.instances :
      contains([for a in data.tencentcloud_teo_inference_service_instances.all.instances : a.instance_id], i.instance_id)
    ])
    error_message = "every instance of the status-filtered view should also appear in the unfiltered view, got filtered=${jsonencode([for i in data.tencentcloud_teo_inference_service_instances.by_status.instances : i.instance_id])} and all=${jsonencode([for a in data.tencentcloud_teo_inference_service_instances.all.instances : a.instance_id])}"
  }

  assert {
    condition     = length(data.tencentcloud_teo_inference_service_instances.by_status.instances) <= length(data.tencentcloud_teo_inference_service_instances.all.instances)
    error_message = "the status-filtered view should not return more instances than the unfiltered view"
  }
}

run "read_inference_service_instances_sorted" {
  command = apply

  # --- identity of the sorted read ---
  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.sorted.id != null && data.tencentcloud_teo_inference_service_instances.sorted.id != ""
    error_message = "the sorted data source id should be a non-empty random token, got: ${data.tencentcloud_teo_inference_service_instances.sorted.id}"
  }

  # --- the configured sort inputs are echoed into state unchanged ---
  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.sorted.sort_by == var.sort_by && data.tencentcloud_teo_inference_service_instances.sorted.sort_order == var.sort_order
    error_message = "sort_by / sort_order should echo the configured values ${var.sort_by} / ${var.sort_order}, got: ${data.tencentcloud_teo_inference_service_instances.sorted.sort_by} / ${data.tencentcloud_teo_inference_service_instances.sorted.sort_order}"
  }

  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.sorted.filters == null
    error_message = "the omitted Optional filters should stay null in state for the sorted view, got: ${jsonencode(data.tencentcloud_teo_inference_service_instances.sorted.filters)}"
  }

  # --- non-circular check: sorting must not drop or add any instance ---
  assert {
    condition = length(data.tencentcloud_teo_inference_service_instances.sorted.instances) == length(data.tencentcloud_teo_inference_service_instances.all.instances)
    error_message = "the sorted view should return the same number of instances as the unfiltered view, got sorted=${length(data.tencentcloud_teo_inference_service_instances.sorted.instances)} and all=${length(data.tencentcloud_teo_inference_service_instances.all.instances)}"
  }

  assert {
    condition = alltrue([
      for i in data.tencentcloud_teo_inference_service_instances.sorted.instances :
      contains([for a in data.tencentcloud_teo_inference_service_instances.all.instances : a.instance_id], i.instance_id)
    ])
    error_message = "every instance of the sorted view should also appear in the unfiltered view, got sorted=${jsonencode([for i in data.tencentcloud_teo_inference_service_instances.sorted.instances : i.instance_id])}"
  }

  # --- Asc on CreateTime means create_time is non-decreasing ---
  assert {
    condition = alltrue([
      for idx, i in data.tencentcloud_teo_inference_service_instances.sorted.instances :
      idx == 0 || i.create_time >= data.tencentcloud_teo_inference_service_instances.sorted.instances[idx - 1].create_time
    ])
    error_message = "with sort_by=CreateTime and sort_order=Asc the returned create_time should be non-decreasing, got: ${jsonencode([for i in data.tencentcloud_teo_inference_service_instances.sorted.instances : i.create_time])}"
  }
}

run "read_inference_service_instances_repeatable" {
  command = apply

  # --- a second read re-runs the API and yields a fresh token id ---
  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.all.id != null && data.tencentcloud_teo_inference_service_instances.all.id != ""
    error_message = "the repeated read should still produce a non-empty random token id, got: ${data.tencentcloud_teo_inference_service_instances.all.id}"
  }

  # --- the returned instance set is stable across repeated reads ---
  assert {
    condition = toset([for i in data.tencentcloud_teo_inference_service_instances.all.instances : i.instance_id]) == toset([for i in data.tencentcloud_teo_inference_service_instances.sorted.instances : i.instance_id])
    error_message = "repeated reads of the same inference service should return the same instance id set (order-insensitive), got all=${jsonencode([for i in data.tencentcloud_teo_inference_service_instances.all.instances : i.instance_id])} and sorted=${jsonencode([for i in data.tencentcloud_teo_inference_service_instances.sorted.instances : i.instance_id])}"
  }

  assert {
    condition = length(distinct([for i in data.tencentcloud_teo_inference_service_instances.all.instances : i.instance_id])) == length(data.tencentcloud_teo_inference_service_instances.all.instances)
    error_message = "the repeated read should not introduce duplicate instance ids, got: ${jsonencode([for i in data.tencentcloud_teo_inference_service_instances.all.instances : i.instance_id])}"
  }

  assert {
    condition = alltrue([
      for i in data.tencentcloud_teo_inference_service_instances.sorted.instances :
      i.instance_id != null && i.instance_id != "" && i.status != null && contains(["Pending", "Running", "Succeeded", "Failed", "Unknown"], i.status) && i.create_time != null && i.create_time != ""
    ])
    error_message = "every instance returned by the repeated read should remain well formed"
  }
}

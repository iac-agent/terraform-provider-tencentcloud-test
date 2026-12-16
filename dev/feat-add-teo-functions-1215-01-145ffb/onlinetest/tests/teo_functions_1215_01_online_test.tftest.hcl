# Online tests for tencentcloud_teo_functions_1215_01 (DescribeFunctions, TEO
# v2022-09-01).
#
# The data source is read-only and takes no override/mock: every assertion
# below is checked against the value returned by the real cloud API at apply
# time. To have a known cloud object to query, the case creates its own edge
# function (tencentcloud_teo_function) inside the given site first, then reads
# it back through the data source. `terraform test` destroys the function at
# teardown; the site supplied via var.zone_id is only a container.
#
# Covered here:
#   - Read (Required zone_id only): `id` random token non-empty, zone_id echoed
#     back, functions list readable, the created function is part of the result
#     with its function_id / zone_id / name / remark / content / domain /
#     create_time / update_time / domain_compliance_restrictions fields;
#   - Read (function_ids filter): exact function_ids query returns exactly the
#     created function, and the configured function_ids stays in state;
#   - Read (filters name fuzzy match): configured filters kept in state, the
#     created function is returned by the name filter;
#   - Update + Read (second run): the function remark is changed in place
#     (remark is Optional and not ForceNew) and the data sources observe the new
#     remark from the cloud;
#   - Full destroyability: `terraform test` destroys the function at teardown.

run "read_functions_online" {
  command = apply

  # The fixture function must exist with a non-empty cloud ID.
  assert {
    condition     = local.created_function.function_id != ""
    error_message = "the edge function created by the case should have a non-empty function_id"
  }

  # The state id is a random token generated at read time, never empty.
  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.all.id != ""
    error_message = "id should be a non-empty random token generated at read time"
  }

  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.by_ids.id != ""
    error_message = "the function_ids-filtered query should also produce a non-empty random token"
  }

  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.by_name.id != ""
    error_message = "the name-filtered query should also produce a non-empty random token"
  }

  # The configured query inputs must be echoed back from the config.
  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.all.zone_id == var.zone_id
    error_message = "zone_id should be the queried site ID, got: ${data.tencentcloud_teo_functions_1215_01.all.zone_id}"
  }

  assert {
    condition     = data.tencentcloud_teo_functions_1215_01.by_ids.zone_id == var.zone_id && tolist(data.tencentcloud_teo_functions_1215_01.by_ids.function_ids) == tolist([local.created_function.function_id])
    error_message = "the function_ids query should keep zone_id and function_ids in state, got: ${jsonencode(data.tencentcloud_teo_functions_1215_01.by_ids.function_ids)}"
  }

  assert {
    condition = (
      length(data.tencentcloud_teo_functions_1215_01.by_name.filters) == 1 &&
      data.tencentcloud_teo_functions_1215_01.by_name.filters[0].name == "name" &&
      tolist(data.tencentcloud_teo_functions_1215_01.by_name.filters[0].values) == tolist([var.function_name])
    )
    error_message = "the configured filters (name -> [function_name]) should be kept in state, got: ${jsonencode(data.tencentcloud_teo_functions_1215_01.by_name.filters)}"
  }

  # functions is a Computed list returned by the real DescribeFunctions; the
  # freshly created function must be part of the unfiltered result.
  assert {
    condition     = can(length(local.all_functions)) && length(local.all_functions) >= 1
    error_message = "the unfiltered query of site ${var.zone_id} should return at least the function created by the case, got ${try(length(local.all_functions), -1)}"
  }

  # Every returned function must belong to the queried site and carry its
  # identity plus readable nested/timestamp fields.
  assert {
    condition = alltrue([
      for f in local.all_functions :
      f.function_id != "" && f.zone_id == var.zone_id &&
      can(f.name) && can(f.remark) && can(f.content) && can(f.domain) &&
      can(f.create_time) && can(f.update_time) &&
      can(length(f.domain_compliance_restrictions)) &&
      alltrue([for r in f.domain_compliance_restrictions : can(r.reason) && can(r.region)])
    ])
    error_message = "every returned function should belong to site ${var.zone_id} and expose readable fields, got: ${jsonencode(local.all_functions)}"
  }

  # The created function must appear in the unfiltered result with the fields
  # configured by this case read back from the cloud.
  assert {
    condition = (
      length(local.found_in_all) == 1 &&
      local.found_in_all[0].function_id == local.created_function.function_id &&
      local.found_in_all[0].zone_id == var.zone_id &&
      startswith(local.found_in_all[0].name, var.function_name) &&
      local.found_in_all[0].remark == var.function_remark &&
      local.found_in_all[0].content == var.function_content &&
      local.found_in_all[0].create_time != ""
    )
    error_message = "the created function should appear in the unfiltered result with name=${var.function_name}, remark=${var.function_remark}, got: ${jsonencode(local.found_in_all)}"
  }

  # The function_ids filter must return exactly the created function.
  assert {
    condition = (
      length(local.id_functions) == 1 &&
      local.id_functions[0].function_id == local.created_function.function_id &&
      local.id_functions[0].remark == var.function_remark
    )
    error_message = "the function_ids filter should return exactly the created function, got: ${jsonencode(local.id_functions)}"
  }

  # The name filter is pushed down to the cloud: the created function must be
  # one of the returned functions, and every returned function must be part of
  # the unfiltered result of the same site.
  assert {
    condition     = length(local.found_in_name) == 1
    error_message = "the name filter (${var.function_name}) should return the created function, got: ${jsonencode([for f in local.name_functions : f.function_id])}"
  }

  assert {
    condition = alltrue([
      for f in local.name_functions : contains([for a in local.all_functions : a.function_id], f.function_id)
    ])
    error_message = "the name-filtered query must only return functions present in the unfiltered result of site ${var.zone_id}, got filtered: ${jsonencode([for f in local.name_functions : f.function_id])} vs all: ${jsonencode([for a in local.all_functions : a.function_id])}"
  }
}

run "update_remark_then_read_online" {
  command = apply

  variables {
    simulate_update = true
  }

  # remark is Optional and not ForceNew: it is updated in place through the
  # real ModifyFunction while the immutable name / zone_id stay untouched.
  assert {
    condition     = local.created_function.function_id != ""
    error_message = "the in-place remark update must not recreate the function"
  }

  assert {
    condition     = local.created_function.remark == "${var.function_remark} (v2)"
    error_message = "remark should be updated in place through the real ModifyFunction, got: ${local.created_function.remark}"
  }

  # The data source must observe the new remark from the cloud on both the
  # unfiltered and the function_ids-filtered read.
  assert {
    condition = (
      length(local.found_in_all) == 1 &&
      local.found_in_all[0].function_id == local.created_function.function_id &&
      local.found_in_all[0].remark == "${var.function_remark} (v2)" &&
      startswith(local.found_in_all[0].name, var.function_name)
    )
    error_message = "the unfiltered read after update should report the new remark, got: ${jsonencode(local.found_in_all)}"
  }

  assert {
    condition = (
      length(local.id_functions) == 1 &&
      local.id_functions[0].function_id == local.created_function.function_id &&
      local.id_functions[0].remark == "${var.function_remark} (v2)"
    )
    error_message = "the function_ids read after update should report the new remark, got: ${jsonencode(local.id_functions)}"
  }

  assert {
    condition     = length(local.found_in_name) == 1 && local.found_in_name[0].remark == "${var.function_remark} (v2)"
    error_message = "the name-filtered read after update should report the new remark, got: ${jsonencode(local.found_in_name)}"
  }
}

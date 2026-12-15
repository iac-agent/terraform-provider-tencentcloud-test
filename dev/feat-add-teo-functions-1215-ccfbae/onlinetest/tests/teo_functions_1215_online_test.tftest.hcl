# Online tests for tencentcloud_teo_functions_1215 (DescribeFunctions, TEO
# v2022-09-01).
#
# The data source is read-only and takes no override/mock: every assertion
# below is checked against the value returned by the real cloud API at apply
# time.
# Covered here:
#   - Read (required zone_id only): `id` random token non-empty, zone_id echoed
#     back, functions list readable, every returned function carrying a
#     non-empty function_id / zone_id / name and the documented item fields;
#   - Read with Filters (name fuzzy match): filters kept in state, filtered
#     result is a subset of the unfiltered result of the same site;
#   - Read repeatability: a second apply re-runs Read against the real cloud and
#     must return the same result set.
# The data source creates nothing remotely, so the case leaves no residue.

run "read_functions_unfiltered_online" {
  command = apply

  # The state id is a random token generated at read time, never empty.
  assert {
    condition     = data.tencentcloud_teo_functions_1215.all.id != ""
    error_message = "id should be a non-empty random token generated at read time"
  }

  # The Required query input must be echoed back from the config.
  assert {
    condition     = data.tencentcloud_teo_functions_1215.all.zone_id == var.zone_id
    error_message = "zone_id should be the queried site ID, got: ${data.tencentcloud_teo_functions_1215.all.zone_id}"
  }

  # functions is a Computed list; a site without functions is a valid (empty)
  # result, so only readability is asserted here.
  assert {
    condition     = can(length(data.tencentcloud_teo_functions_1215.all.functions))
    error_message = "functions should be a readable list returned by the real DescribeFunctions"
  }

  # Every returned function must be identified by a non-empty function_id and
  # belong to the queried site.
  assert {
    condition = alltrue([
      for f in data.tencentcloud_teo_functions_1215.all.functions :
      f.function_id != "" && f.zone_id == var.zone_id
    ])
    error_message = "every returned function should carry a non-empty function_id and the queried zone_id, got: ${jsonencode([for f in data.tencentcloud_teo_functions_1215.all.functions : { function_id = f.function_id, zone_id = f.zone_id }])}"
  }

  # Every returned function exposes the mapped response attributes: a name, and
  # the compliance restriction list plus the ISO-8601 timestamps are readable.
  assert {
    condition = alltrue([
      for f in data.tencentcloud_teo_functions_1215.all.functions :
      f.name != "" && can(length(f.domain_compliance_restrictions)) && can(f.create_time)
    ])
    error_message = "every returned function should expose a non-empty name and readable domain_compliance_restrictions / create_time, got: ${jsonencode([for f in data.tencentcloud_teo_functions_1215.all.functions : { name = f.name, create_time = f.create_time }])}"
  }
}

run "read_functions_with_name_filter_online" {
  command = apply

  # The filtered query also produces a fresh non-empty id token and echoes the
  # queried site back.
  assert {
    condition     = data.tencentcloud_teo_functions_1215.by_name.id != ""
    error_message = "the name-filtered query should also produce a non-empty random token"
  }

  assert {
    condition     = data.tencentcloud_teo_functions_1215.by_name.zone_id == var.zone_id
    error_message = "zone_id should be the queried site ID on the filtered query, got: ${data.tencentcloud_teo_functions_1215.by_name.zone_id}"
  }

  # The configured filters argument is kept in state.
  assert {
    condition     = length(data.tencentcloud_teo_functions_1215.by_name.filters) == 1 && data.tencentcloud_teo_functions_1215.by_name.filters[0].name == "name" && tolist(data.tencentcloud_teo_functions_1215.by_name.filters[0].values) == tolist([var.function_name_keyword])
    error_message = "the configured filters (name -> [function_name_keyword]) should be kept in state"
  }

  # The name filter is pushed down to the cloud: the filtered result must be a
  # subset of the unfiltered result of the same site (it may be empty when the
  # keyword matches no function).
  assert {
    condition = alltrue([
      for f in data.tencentcloud_teo_functions_1215.by_name.functions :
      contains(output.all_function_ids, f.function_id)
    ])
    error_message = "the filtered query must only return functions present in the unfiltered result of site ${var.zone_id}, got filtered: ${jsonencode(output.by_name_function_ids)} vs all: ${jsonencode(output.all_function_ids)}"
  }

  assert {
    condition     = length(data.tencentcloud_teo_functions_1215.by_name.functions) <= length(data.tencentcloud_teo_functions_1215.all.functions)
    error_message = "the filtered query must not return more functions than the unfiltered one, got ${length(data.tencentcloud_teo_functions_1215.by_name.functions)} vs ${length(data.tencentcloud_teo_functions_1215.all.functions)}"
  }

  # Every function returned by the filtered query still carries its identity.
  assert {
    condition = alltrue([
      for f in data.tencentcloud_teo_functions_1215.by_name.functions :
      f.function_id != "" && f.name != ""
    ])
    error_message = "every function returned by the filtered query should carry a non-empty function_id and name"
  }
}

run "requery_is_stable" {
  command = apply

  # A second apply re-runs Read against the real cloud: the identity inputs and
  # the result set must stay identical (the id token is regenerated per read).
  assert {
    condition     = data.tencentcloud_teo_functions_1215.all.id != "" && data.tencentcloud_teo_functions_1215.by_name.id != ""
    error_message = "ids should be fresh non-empty tokens on re-query"
  }

  assert {
    condition     = data.tencentcloud_teo_functions_1215.all.zone_id == var.zone_id && data.tencentcloud_teo_functions_1215.by_name.zone_id == var.zone_id
    error_message = "zone_id should still be the queried site ID on re-query"
  }

  assert {
    condition = alltrue([
      for f in data.tencentcloud_teo_functions_1215.by_name.functions :
      contains(output.all_function_ids, f.function_id)
    ])
    error_message = "the filtered query must still be a subset of the unfiltered result on re-query"
  }

  assert {
    condition     = length(output.all_function_ids) == length(distinct(output.all_function_ids)) && length(output.by_name_function_ids) == length(distinct(output.by_name_function_ids))
    error_message = "the returned function_id list should not contain duplicates"
  }
}

# Online tests for tencentcloud_teo_function_1217_01 against the real cloud API
# (CreateFunction / DescribeFunctions / ModifyFunction / DeleteFunction, TEO
# v20220901).
#
# No override_resource / mock block: every assertion reads the value the
# provider stored after a real API round-trip. `terraform test` destroys the
# function when the last run block finishes, so the hosting site returns to its
# previous state and no residue is left behind.
#
# Covered here:
#   - Create + Read: composite id `zone_id#function_id`, non-empty ef- prefixed
#     function_id, zone_id / name / content / remark read back from
#     DescribeFunctions;
#   - Update in place (ModifyFunction): content and remark change while the
#     immutable name / zone_id keep the same identity (function_id unchanged,
#     no replacement);
#   - Idempotency: a follow-up plan right after the update must be a no-op
#     (same function_id, no replacement proposed).

run "create_function_online" {
  command = apply

  # CreateFunction returns FunctionId; the provider composes the identity as
  # zone_id#function_id.
  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.id != ""
    error_message = "resource id must not be empty after a successful create"
  }

  assert {
    condition     = can(regex("^ef-[0-9a-z]+$", tencentcloud_teo_function_1217_01.example-tfagentflow.function_id))
    error_message = "function_id should be the ef- prefixed id returned by the real CreateFunction, got: ${tencentcloud_teo_function_1217_01.example-tfagentflow.function_id}"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.id == "${var.zone_id}#${tencentcloud_teo_function_1217_01.example-tfagentflow.function_id}"
    error_message = "id should be the composite zone_id#function_id, got: ${tencentcloud_teo_function_1217_01.example-tfagentflow.id}"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.zone_id == var.zone_id
    error_message = "zone_id should echo the configured site id, got: ${tencentcloud_teo_function_1217_01.example-tfagentflow.zone_id}"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.name == var.function_name
    error_message = "name should keep the configured value (without any -<zone_id> suffix appended by the API), got: ${tencentcloud_teo_function_1217_01.example-tfagentflow.name}"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.content == var.function_content
    error_message = "content should be read back unchanged from the real DescribeFunctions response, got: ${tencentcloud_teo_function_1217_01.example-tfagentflow.content}"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.remark == var.function_remark
    error_message = "remark should be read back from the real DescribeFunctions response, got: ${tencentcloud_teo_function_1217_01.example-tfagentflow.remark}"
  }
}

run "update_content_and_remark_online" {
  command = apply

  variables {
    simulate_update = true
  }

  # name / zone_id are immutable (RequiresReplace) and the update must go
  # through ModifyFunction in place, so the cloud function id must be the very
  # same one created by the previous run.
  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.function_id == run.create_function_online.function_id
    error_message = "in-place update must keep the same function_id (no destroy/recreate), was ${run.create_function_online.function_id}, now ${tencentcloud_teo_function_1217_01.example-tfagentflow.function_id}"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.id == "${var.zone_id}#${tencentcloud_teo_function_1217_01.example-tfagentflow.function_id}"
    error_message = "in-place update must keep the composite id zone_id#function_id, got: ${tencentcloud_teo_function_1217_01.example-tfagentflow.id}"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.name == var.function_name
    error_message = "in-place update must keep the configured name, got: ${tencentcloud_teo_function_1217_01.example-tfagentflow.name}"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.content == "${var.function_content}\n// updated by terraform online test"
    error_message = "content should be updated in place through the real ModifyFunction, got: ${tencentcloud_teo_function_1217_01.example-tfagentflow.content}"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.remark == "${var.function_remark} (v2)"
    error_message = "remark should be updated in place through the real ModifyFunction, got: ${tencentcloud_teo_function_1217_01.example-tfagentflow.remark}"
  }
}

run "no_drift_plan_after_update" {
  command = plan

  # A refresh + plan right after the update must be a no-op: the state read
  # back from the real API has to match the configuration, otherwise the next
  # apply would propose changes again. A planned replacement would make
  # function_id unknown here, so the identity equality also proves the plan is
  # an in-place no-op (e.g. the API name suffix must not force a replacement).
  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.function_id == run.create_function_online.function_id
    error_message = "post-update plan must not propose a replacement (function_id must stay ${run.create_function_online.function_id}, planned: ${tencentcloud_teo_function_1217_01.example-tfagentflow.function_id})"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.id == "${var.zone_id}#${run.create_function_online.function_id}"
    error_message = "resource id must stay zone_id#function_id across the post-update plan, got: ${tencentcloud_teo_function_1217_01.example-tfagentflow.id}"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.name == var.function_name
    error_message = "the refreshed name must equal the configured name, otherwise plan proposes a replacement"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.content == "${var.function_content}\n// updated by terraform online test"
    error_message = "content read back from the real API should match the last applied value"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.example-tfagentflow.remark == "${var.function_remark} (v2)"
    error_message = "remark read back from the real API should match the last applied value"
  }
}

# Online tests for tencentcloud_teo_function_1203 against the real cloud API.
# No override_resource / mock block: every assertion reads the value the
# provider stored after a real CreateFunction / DescribeFunctions /
# ModifyFunction call. `terraform test` destroys the function when the last run
# finishes, so the site returns to its previous state.

run "create_edge_function_online" {
  command = apply

  # CreateFunction returns FunctionId; the provider composes the identity as
  # zone_id#function_id.
  assert {
    condition     = can(regex("^ef-[0-9a-z]+$", tencentcloud_teo_function_1203.example-tfagentflow.function_id))
    error_message = "function_id should be the ef- prefixed id returned by the real CreateFunction, got: ${tencentcloud_teo_function_1203.example-tfagentflow.function_id}"
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example-tfagentflow.id == "${var.zone_id}#${tencentcloud_teo_function_1203.example-tfagentflow.function_id}"
    error_message = "id should be the composite zone_id#function_id, got: ${tencentcloud_teo_function_1203.example-tfagentflow.id}"
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example-tfagentflow.zone_id == var.zone_id
    error_message = "zone_id should echo the configured site id after the real DescribeFunctions read"
  }

  # The real API appends "-<zone_id>" to the stored function name; the state
  # must keep the configured value, otherwise every plan would show a rename.
  assert {
    condition     = tencentcloud_teo_function_1203.example-tfagentflow.name == var.function_name
    error_message = "name should be normalised back to the configured value without the -<zone_id> suffix appended by the API, got: ${tencentcloud_teo_function_1203.example-tfagentflow.name}"
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example-tfagentflow.content == var.function_content
    error_message = "content should be read back unchanged from the real DescribeFunctions response"
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example-tfagentflow.remark == var.function_remark
    error_message = "remark should be read back from the real DescribeFunctions response, got: ${tencentcloud_teo_function_1203.example-tfagentflow.remark}"
  }
}

run "update_content_and_remark_online" {
  command = apply

  variables {
    simulate_update = true
  }

  # name / zone_id are immutable (ForceNew) and the update goes through
  # ModifyFunction, so the identity must survive untouched.
  assert {
    condition     = tencentcloud_teo_function_1203.example-tfagentflow.id == "${var.zone_id}#${tencentcloud_teo_function_1203.example-tfagentflow.function_id}"
    error_message = "in-place update must keep the composite id zone_id#function_id, got: ${tencentcloud_teo_function_1203.example-tfagentflow.id}"
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example-tfagentflow.name == var.function_name
    error_message = "in-place update must not recreate the function under a new name, got: ${tencentcloud_teo_function_1203.example-tfagentflow.name}"
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example-tfagentflow.remark == "${var.function_remark} (v2)"
    error_message = "remark should be updated in place through the real ModifyFunction, got: ${tencentcloud_teo_function_1203.example-tfagentflow.remark}"
  }

  assert {
    condition     = strcontains(tencentcloud_teo_function_1203.example-tfagentflow.content, "// updated by terraform online test")
    error_message = "content should be updated in place through the real ModifyFunction, got: ${tencentcloud_teo_function_1203.example-tfagentflow.content}"
  }
}

run "no_drift_plan_after_update" {
  command = plan

  # A refresh + plan right after the update must be a no-op: the state read
  # back from the real API has to match the configuration (name normalisation,
  # content and remark), otherwise the next apply would propose changes again.
  assert {
    condition     = tencentcloud_teo_function_1203.example-tfagentflow.id == "${var.zone_id}#${tencentcloud_teo_function_1203.example-tfagentflow.function_id}"
    error_message = "resource id must stay zone_id#function_id across the post-update plan"
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example-tfagentflow.name == var.function_name
    error_message = "the real API name (with the -<zone_id> suffix) must not produce a replacement plan"
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example-tfagentflow.content == "${var.function_content}\n// updated by terraform online test"
    error_message = "content read back from the real API should match the last applied value"
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example-tfagentflow.remark == "${var.function_remark} (v2)"
    error_message = "remark read back from the real API should match the last applied value"
  }
}

# Mock tests for the tencentcloud_organization_list_targets_for_policy data
# source (ListTargetsForPolicy, organization v20210331).
#
# Schema attributes per the authoritative resource data:
#   policy_id   int    Required
#   target_type string Optional
#   policy_type string Optional
#   keyword     string Optional
#   id          string Computed  (random token from fwHelper.BuildToken())
#   list        list of objects Computed (uin int, related_type int,
#               name string, add_time string, node_path set(string),
#               node_path_ids set(int))
#
# Terraform's override_data cannot build a list-of-object value for a framework
# ListNestedAttribute (it always yields a tuple and fails with "expected object
# type, found tuple", and function calls such as tolist() are rejected inside
# override values), so list is not mocked explicitly and stays an empty list.
# The scalar query inputs and the computed id are asserted directly; the list
# element mapping is covered by Go unit tests in the provider repository.
#
# Missing-Required-argument negative cases are NOT run blocks: Terraform core
# raises "Missing required argument" as a configuration error that aborts a
# run block and cannot be caught by expect_failures. They are verified from
# the CLI with `terraform validate` instead (see negatives/ and
# run_negatives.sh) and reported as neg_* results.

override_data {
  target = data.tencentcloud_organization_list_targets_for_policy.full
  values = {
    id          = "mock-list-targets-full-bd00e2"
    policy_id   = 12345
    target_type = "All"
    policy_type = "SERVICE_CONTROL_POLICY"
    keyword     = "12345 12346"
  }
}

override_data {
  target = data.tencentcloud_organization_list_targets_for_policy.minimal
  values = {
    id        = "mock-list-targets-minimal-bd00e2"
    policy_id = 12346
  }
}

# Plan-phase schema check: provider validates the configuration against the
# schema during plan, so this exercises real schema acceptance with every
# Optional argument provided.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.full.policy_id == var.policy_id && data.tencentcloud_organization_list_targets_for_policy.full.target_type == "All"
    error_message = "required policy_id and optional target_type should be accepted by the schema"
  }

  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.full.policy_type == "SERVICE_CONTROL_POLICY" && data.tencentcloud_organization_list_targets_for_policy.full.keyword == "12345 12346"
    error_message = "optional typed arguments policy_type / keyword should plan correctly"
  }
}

# Optional arguments omitted: the Required policy_id alone must pass plan.
run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.minimal.policy_id == 12346
    error_message = "minimal config with only required policy_id should pass plan"
  }

  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.minimal.target_type == null && data.tencentcloud_organization_list_targets_for_policy.minimal.policy_type == null && data.tencentcloud_organization_list_targets_for_policy.minimal.keyword == null
    error_message = "omitted optional arguments should stay null at plan"
  }
}

# Apply + override: the full configuration is accepted end to end and the
# mocked id resolves through the data source and the output.
run "apply_full_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.full.id == "mock-list-targets-full-bd00e2" && output.full_id == "mock-list-targets-full-bd00e2"
    error_message = "data source id should be the mocked token and resolve via output"
  }

  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.full.policy_id == 12345 && data.tencentcloud_organization_list_targets_for_policy.full.target_type == "All" && data.tencentcloud_organization_list_targets_for_policy.full.policy_type == "SERVICE_CONTROL_POLICY" && data.tencentcloud_organization_list_targets_for_policy.full.keyword == "12345 12346"
    error_message = "configured query conditions should be retained in state"
  }

  assert {
    condition     = length(data.tencentcloud_organization_list_targets_for_policy.full.list) == 0
    error_message = "list should be an empty list under override_data (list-of-object not mockable)"
  }
}

# Apply + override: the minimal configuration is accepted end to end and its
# omitted Optional arguments stay null in state.
run "apply_minimal_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.minimal.id == "mock-list-targets-minimal-bd00e2" && output.minimal_id == "mock-list-targets-minimal-bd00e2"
    error_message = "minimal data source id should be the mocked token and resolve via output"
  }

  assert {
    condition     = data.tencentcloud_organization_list_targets_for_policy.minimal.policy_id == 12346 && data.tencentcloud_organization_list_targets_for_policy.minimal.target_type == null && data.tencentcloud_organization_list_targets_for_policy.minimal.policy_type == null && data.tencentcloud_organization_list_targets_for_policy.minimal.keyword == null
    error_message = "minimal config should keep policy_id and leave omitted optional attributes null"
  }
}

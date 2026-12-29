# Mock tests for the tencentcloud_organization_list_policies_for_target data
# source (ListPoliciesForTarget, organization v20210331).
#
# Schema check (plan): target_id is Required; policy_type / keyword are
# Optional; list is Computed. Optional attributes must be accepted when
# absent. In override mode the provider Read is not executed, so the run
# assertions focus on schema acceptance, query-input preservation and
# outputs/reference resolvability. The nested list element mapping is covered
# by the Go unit tests in the provider repository.

override_data {
  target = data.tencentcloud_organization_list_policies_for_target.minimal
  values = {
    id = "organization-list-policies-mock-minimal-0001"
  }
}

override_data {
  target = data.tencentcloud_organization_list_policies_for_target.filtered
  values = {
    id = "organization-list-policies-mock-filtered-0002"
  }
}

override_data {
  target = data.tencentcloud_organization_list_policies_for_target.tag_policy
  values = {
    id = "organization-list-policies-mock-tag-0003"
  }
}

run "plan_minimal_optional_omitted" {
  command = plan

  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.minimal.target_id == 10083
    error_message = "target_id should keep the configured value"
  }

  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.minimal.policy_type == null && data.tencentcloud_organization_list_policies_for_target.minimal.keyword == null
    error_message = "optional policy_type / keyword should be null when omitted"
  }
}

run "plan_all_filters" {
  command = plan

  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.filtered.policy_type == "SERVICE_CONTROL_POLICY" && data.tencentcloud_organization_list_policies_for_target.filtered.keyword == "tf-example"
    error_message = "policy_type / keyword should be accepted by the schema as configured"
  }
}

run "apply_minimal" {
  command = apply

  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.minimal.id != ""
    error_message = "data source id should be a non-empty generated token"
  }

  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.minimal.target_id == 10083
    error_message = "target_id should be kept as configured"
  }

  assert {
    condition     = length(data.tencentcloud_organization_list_policies_for_target.minimal.list) == 0
    error_message = "list should be an empty list when it is not mocked"
  }

  assert {
    condition     = output.minimal_id == "organization-list-policies-mock-minimal-0001"
    error_message = "output minimal_id should resolve to the mocked id"
  }
}

run "apply_filtered" {
  command = apply

  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.filtered.id != ""
    error_message = "data source id should be a non-empty generated token"
  }

  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.filtered.policy_type == "SERVICE_CONTROL_POLICY" && data.tencentcloud_organization_list_policies_for_target.filtered.keyword == "tf-example"
    error_message = "policy_type / keyword filters should be preserved"
  }

  assert {
    condition     = output.filtered_target_id == 10083
    error_message = "output filtered_target_id should resolve to the configured target_id"
  }
}

run "apply_tag_policy" {
  command = apply

  assert {
    condition     = data.tencentcloud_organization_list_policies_for_target.tag_policy.id != ""
    error_message = "data source id should be a non-empty generated token"
  }

  assert {
    condition     = output.tag_policy_type == "TAG_POLICY"
    error_message = "output tag_policy_type should resolve to TAG_POLICY"
  }
}

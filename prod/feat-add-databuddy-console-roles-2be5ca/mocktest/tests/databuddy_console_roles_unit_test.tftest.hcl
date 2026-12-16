# Mock tests for the tencentcloud_databuddy_console_roles data source
# (ListConsoleRoles, databuddy v20260715).
#
# Schema: only `role_keyword` is Optional input; `id` and `items` are
# Computed. `items` is a ListNestedAttribute (basic_info / meta_data /
# permissions), and Terraform 1.11's override_data cannot build a tuple value
# for such a list-of-object target ("expected object type, found tuple", and
# function calls are rejected inside override values), so `items` is not
# mocked explicitly and stays an empty list. The mock only provides the
# scalar `id`. The provider Read never runs under override_data, so the real
# value of these cases is plan-stage schema validation (optional argument
# omitted / supplied) and resolution of the computed id and derived outputs.

override_data {
  target = data.tencentcloud_databuddy_console_roles.all
  values = {
    id = "mockdbc-r7k2m9x4"
  }
}

run "plan_optional_role_keyword_omitted" {
  command = plan

  assert {
    condition     = data.tencentcloud_databuddy_console_roles.all.role_keyword == null
    error_message = "optional role_keyword should default to null when omitted"
  }

  assert {
    condition     = can(data.tencentcloud_databuddy_console_roles.all.items)
    error_message = "items attribute should exist on the data source schema"
  }
}

run "plan_with_role_keyword" {
  command = plan

  variables {
    role_keyword = "Console"
  }

  assert {
    condition     = data.tencentcloud_databuddy_console_roles.all.role_keyword == "Console"
    error_message = "role_keyword input should be accepted and preserved in plan"
  }
}

run "apply_with_role_keyword" {
  command = apply

  variables {
    role_keyword = "Console"
  }

  assert {
    condition     = data.tencentcloud_databuddy_console_roles.all.id != ""
    error_message = "data source id should be a non-empty generated token"
  }

  assert {
    condition     = data.tencentcloud_databuddy_console_roles.all.role_keyword == "Console"
    error_message = "role_keyword should keep the configured value after apply"
  }

  assert {
    condition     = length(data.tencentcloud_databuddy_console_roles.all.items) == 0
    error_message = "items should be an empty list when it is not mocked"
  }

  assert {
    condition     = output.role_ids == [] && output.role_names == [] && output.first_role_module_ids == []
    error_message = "outputs derived from items should resolve to empty lists when items is empty"
  }
}

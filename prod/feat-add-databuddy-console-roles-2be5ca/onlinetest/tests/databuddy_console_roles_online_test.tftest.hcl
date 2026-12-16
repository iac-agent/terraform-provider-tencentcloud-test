# Online tests for the tencentcloud_databuddy_console_roles data source
# (ListConsoleRoles, databuddy v20260715).
#
# No override_data / mock values are used: the run blocks apply the data block
# against the real cloud API and assert the actual ListConsoleRoles response.
# The API is a pure read-only list query, so no cloud resource is created or
# destroyed and the test leaves no residue behind.

run "query_all_roles" {
  command = apply

  variables {
    role_keyword = null
  }

  # (1) data source id is the non-empty random token generated at read time
  assert {
    condition     = data.tencentcloud_databuddy_console_roles.all.id != ""
    error_message = "data source id should be a non-empty generated token"
  }

  # optional role_keyword omitted stays null in state
  assert {
    condition     = data.tencentcloud_databuddy_console_roles.all.role_keyword == null
    error_message = "role_keyword should stay null when omitted"
  }

  # items is a list (possibly empty) returned by the real cloud
  assert {
    condition     = data.tencentcloud_databuddy_console_roles.all.items != null && length(data.tencentcloud_databuddy_console_roles.all.items) >= 0
    error_message = "items should be a non-null list"
  }

  # every returned role carries a non-empty basic_info.id and basic_info.name
  assert {
    condition = alltrue([
      for item in data.tencentcloud_databuddy_console_roles.all.items :
      can(item.basic_info.id) && item.basic_info.id != null && item.basic_info.id != "" &&
      can(item.basic_info.name) && item.basic_info.name != null && item.basic_info.name != ""
    ])
    error_message = "every role item should expose a non-empty basic_info.id and basic_info.name"
  }

  # mapped response fields are readable on every item (basic_info / meta_data / permissions)
  assert {
    condition = alltrue([
      for item in data.tencentcloud_databuddy_console_roles.all.items :
      can(item.basic_info.role_type) && can(item.basic_info.source) && can(item.basic_info.group_names) &&
      can(item.meta_data.creator) && can(item.meta_data.create_time) &&
      can(item.meta_data.updater) && can(item.meta_data.update_time) &&
      can(item.permissions)
    ])
    error_message = "every role item should expose the full attribute set: basic_info (role_type/source/group_names), meta_data (creator/create_time/updater/update_time), permissions"
  }

  # every permission entry exposes module_id and permissions strings
  assert {
    condition = alltrue([
      for item in data.tencentcloud_databuddy_console_roles.all.items :
      alltrue([
        for perm in (item.permissions == null ? [] : item.permissions) :
        can(perm.module_id) && can(perm.permissions)
      ])
    ])
    error_message = "every permission entry should expose module_id and permissions"
  }

  # derived outputs resolve consistently with items
  assert {
    condition     = length(output.role_ids) == length(data.tencentcloud_databuddy_console_roles.all.items) && length(output.role_names) == length(data.tencentcloud_databuddy_console_roles.all.items)
    error_message = "outputs derived from items should have the same length as items"
  }
}

run "filter_roles_by_keyword" {
  command = apply

  variables {
    role_keyword = var.role_keyword
  }

  # (1) id stays a non-empty generated token on a filtered query
  assert {
    condition     = data.tencentcloud_databuddy_console_roles.all.id != ""
    error_message = "data source id should be a non-empty generated token"
  }

  # the configured input is preserved after read
  assert {
    condition     = data.tencentcloud_databuddy_console_roles.all.role_keyword == var.role_keyword
    error_message = "role_keyword should keep the configured value after apply"
  }

  # items is a non-null list for the filtered query
  assert {
    condition     = data.tencentcloud_databuddy_console_roles.all.items != null
    error_message = "items should be a non-null list"
  }

  # fuzzy filter semantics: every returned role matches the keyword in name or description
  assert {
    condition = alltrue([
      for item in data.tencentcloud_databuddy_console_roles.all.items :
      contains(lower(coalesce(item.basic_info.name, "")), lower(var.role_keyword)) ||
      contains(lower(coalesce(item.basic_info.description, "")), lower(var.role_keyword))
    ])
    error_message = "every role returned by the filtered query should match role_keyword in its name or description"
  }

  # every returned role still carries a non-empty basic_info.id
  assert {
    condition = alltrue([
      for item in data.tencentcloud_databuddy_console_roles.all.items :
      can(item.basic_info.id) && item.basic_info.id != null && item.basic_info.id != ""
    ])
    error_message = "every role item should expose a non-empty basic_info.id"
  }
}

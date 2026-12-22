# Mocked cloud state for tencentcloud_ckafka_routine_maintenance_task_config
# (DescribeInstances read + ModifyRoutineMaintenanceTask write).
# Values are self-invented mocks consistent with the configured attributes.

override_resource {
  target = tencentcloud_ckafka_routine_maintenance_task_config.minimal
  values = {
    id                  = "ckafka-mock0002"
    instance_id         = "ckafka-mock0002"
    maintenance_type    = "ANALYSIS"
    maintenance_subtype = "MESSAGE_RETENTION_PERIOD"
    topic_name          = null
    configure_threshold = null
    configure_step_size = null
    configure_limit     = null
    planned_time        = null
    extra_config        = null
    status              = null
    week                = null
  }
}

override_resource {
  target = tencentcloud_ckafka_routine_maintenance_task_config.full
  values = {
    id                  = "ckafka-mock0001"
    instance_id         = "ckafka-mock0001"
    maintenance_type    = "QUOTA"
    maintenance_subtype = "INSTANCE_STORAGE_CAPACITY"
    topic_name          = "tf-mock-topic"
    configure_threshold = 80
    configure_step_size = 10
    configure_limit     = 100
    planned_time        = 3600
    extra_config        = "{\"key\":\"value\"}"
    status              = 0
    week                = "1,2,3"
  }
}

# Minimal config (Optional arguments omitted) must pass the schema-level plan.
run "minimal_plan_optional_omitted" {
  command = plan

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.minimal.instance_id == "ckafka-mock0002" && tencentcloud_ckafka_routine_maintenance_task_config.minimal.maintenance_type == "ANALYSIS" && tencentcloud_ckafka_routine_maintenance_task_config.minimal.maintenance_subtype == "MESSAGE_RETENTION_PERIOD"
    error_message = "required arguments should be accepted by the schema and kept in the plan"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.minimal.topic_name == null && tencentcloud_ckafka_routine_maintenance_task_config.minimal.configure_threshold == null && tencentcloud_ckafka_routine_maintenance_task_config.minimal.status == null
    error_message = "omitted Optional arguments should plan as null"
  }
}

# Full config: every Optional argument + timeouts block must pass the plan.
run "full_plan_all_attributes" {
  command = plan

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.full.maintenance_type == "QUOTA" && tencentcloud_ckafka_routine_maintenance_task_config.full.maintenance_subtype == "INSTANCE_STORAGE_CAPACITY" && tencentcloud_ckafka_routine_maintenance_task_config.full.topic_name == "tf-mock-topic"
    error_message = "maintenance_type / maintenance_subtype / topic_name should be accepted in the plan"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.full.configure_threshold == 80 && tencentcloud_ckafka_routine_maintenance_task_config.full.configure_step_size == 10 && tencentcloud_ckafka_routine_maintenance_task_config.full.configure_limit == 100 && tencentcloud_ckafka_routine_maintenance_task_config.full.planned_time == 3600
    error_message = "numeric Optional arguments should be accepted as numbers in the plan"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.full.status == 0 && tencentcloud_ckafka_routine_maintenance_task_config.full.week == "1,2,3" && tencentcloud_ckafka_routine_maintenance_task_config.full.extra_config == "{\"key\":\"value\"}"
    error_message = "status / week / extra_config should be accepted in the plan"
  }
}

# Apply with overrides: verifies config is accepted end-to-end and outputs /
# references resolve.
run "full_apply_with_override" {
  command = apply

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.full.id == "ckafka-mock0001"
    error_message = "id should resolve to the mocked locator value"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.minimal.id == "ckafka-mock0002" && output.minimal_id == "ckafka-mock0002"
    error_message = "minimal id and output should resolve to the mocked locator value"
  }

  assert {
    condition     = output.full_locator == "ckafka-mock0001:QUOTA" && tencentcloud_ckafka_routine_maintenance_task_config.full.configure_limit == 100 && tencentcloud_ckafka_routine_maintenance_task_config.full.planned_time == 3600
    error_message = "outputs should be resolvable and configured values kept"
  }
}

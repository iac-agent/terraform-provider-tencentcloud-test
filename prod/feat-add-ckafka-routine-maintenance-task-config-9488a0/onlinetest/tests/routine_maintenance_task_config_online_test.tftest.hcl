# Online tests for tencentcloud_ckafka_routine_maintenance_task_config
# (DescribeInstances read + ModifyRoutineMaintenanceTask write + async wait
# DescribeTaskStatus, ckafka v20190819, framework config subtype).
#
# No override_resource and no mock data here: `terraform test` runs against the
# real cloud and every assert below checks values returned/accepted by the real
# CKafka APIs of the executing account.
#
# The resource is a config subtype on a CKafka instance: its state id IS the
# instance_id locator. Destroying it only removes it from state; the CKafka
# instance created by main.tf (POSTPAID_BY_HOUR, delete protection disabled) is
# destroyed by `terraform test` at the end of the run, so nothing is left
# behind. When dependency variables (instance_id / vpc_id / subnet_id) are
# supplied, the matching self-created dependency is skipped (count = 0).
#
# Run blocks share the same state: the first one covers Create + Read, the
# second one re-applies with updated optional attributes (configure_threshold /
# configure_limit) to exercise the in-place Update path of
# ModifyRoutineMaintenanceTask without replacing the resource, and the third
# one checks that the converged configuration is stable on re-plan.

run "create_routine_maintenance_task_config" {
  command = apply

  # --- identity returned after the write path ---
  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.id != "" && tencentcloud_ckafka_routine_maintenance_task_config.example.id != null
    error_message = "id should be the non-empty locator returned after the apply, got: ${tencentcloud_ckafka_routine_maintenance_task_config.example.id}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.id == local.instance_id
    error_message = "the state id of a config subtype should equal the instance_id locator ${local.instance_id}, got: ${tencentcloud_ckafka_routine_maintenance_task_config.example.id}"
  }

  assert {
    condition     = can(regex("^ckafka-[A-Za-z0-9]+$", local.instance_id))
    error_message = "the hosting CKafka instance id should be a ckafka- prefixed cloud id, got: ${local.instance_id}"
  }

  # --- required configuration arguments accepted by ModifyRoutineMaintenanceTask ---
  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.instance_id == local.instance_id
    error_message = "instance_id should keep the configured locator ${local.instance_id}, got: ${tencentcloud_ckafka_routine_maintenance_task_config.example.instance_id}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.maintenance_type == var.maintenance_type
    error_message = "maintenance_type should keep the configured value ${var.maintenance_type}, got: ${tencentcloud_ckafka_routine_maintenance_task_config.example.maintenance_type}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.maintenance_subtype == var.maintenance_subtype
    error_message = "maintenance_subtype should keep the configured value ${var.maintenance_subtype}, got: ${tencentcloud_ckafka_routine_maintenance_task_config.example.maintenance_subtype}"
  }

  # --- optional configuration arguments sent to ModifyRoutineMaintenanceTask ---
  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.topic_name == var.topic_name
    error_message = "topic_name should keep the configured value ${var.topic_name}, got: ${tencentcloud_ckafka_routine_maintenance_task_config.example.topic_name}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.configure_threshold == var.configure_threshold
    error_message = "configure_threshold should keep the configured value ${var.configure_threshold}, got: ${jsonencode(tencentcloud_ckafka_routine_maintenance_task_config.example.configure_threshold)}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.configure_step_size == var.configure_step_size
    error_message = "configure_step_size should keep the configured value ${var.configure_step_size}, got: ${jsonencode(tencentcloud_ckafka_routine_maintenance_task_config.example.configure_step_size)}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.configure_limit == var.configure_limit
    error_message = "configure_limit should keep the configured value ${var.configure_limit}, got: ${jsonencode(tencentcloud_ckafka_routine_maintenance_task_config.example.configure_limit)}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.planned_time == var.planned_time
    error_message = "planned_time should keep the configured value ${var.planned_time}, got: ${jsonencode(tencentcloud_ckafka_routine_maintenance_task_config.example.planned_time)}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.extra_config == var.extra_config
    error_message = "extra_config should keep the configured value ${var.extra_config}, got: ${tencentcloud_ckafka_routine_maintenance_task_config.example.extra_config}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.status == var.status
    error_message = "status should keep the configured value ${var.status}, got: ${jsonencode(tencentcloud_ckafka_routine_maintenance_task_config.example.status)}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.week == var.week
    error_message = "week should keep the configured value ${var.week}, got: ${tencentcloud_ckafka_routine_maintenance_task_config.example.week}"
  }
}

run "update_routine_maintenance_task_config" {
  command = apply

  # ModifyRoutineMaintenanceTask: configure_threshold / configure_limit are
  # changed in place (neither is ForceNew; only instance_id is RequiresReplace).
  variables {
    configure_threshold = 85
    configure_limit     = 200
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.id == run.create_routine_maintenance_task_config.routine_maintenance_task_config_id
    error_message = "an attribute update must keep the same resource, expected ${run.create_routine_maintenance_task_config.routine_maintenance_task_config_id}, got: ${tencentcloud_ckafka_routine_maintenance_task_config.example.id}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.instance_id == local.instance_id
    error_message = "instance_id must stay unchanged by the attribute update, got: ${tencentcloud_ckafka_routine_maintenance_task_config.example.instance_id}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.configure_threshold == 85
    error_message = "configure_threshold should be updated to 85, got: ${jsonencode(tencentcloud_ckafka_routine_maintenance_task_config.example.configure_threshold)}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.configure_limit == 200
    error_message = "configure_limit should be updated to 200, got: ${jsonencode(tencentcloud_ckafka_routine_maintenance_task_config.example.configure_limit)}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.maintenance_type == var.maintenance_type && tencentcloud_ckafka_routine_maintenance_task_config.example.maintenance_subtype == var.maintenance_subtype
    error_message = "maintenance_type/maintenance_subtype should stay ${var.maintenance_type}/${var.maintenance_subtype} after the update, got: ${jsonencode([tencentcloud_ckafka_routine_maintenance_task_config.example.maintenance_type, tencentcloud_ckafka_routine_maintenance_task_config.example.maintenance_subtype])}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.topic_name == var.topic_name && tencentcloud_ckafka_routine_maintenance_task_config.example.status == var.status
    error_message = "topic_name/status should stay unchanged by the attribute update, got: ${jsonencode([tencentcloud_ckafka_routine_maintenance_task_config.example.topic_name, tencentcloud_ckafka_routine_maintenance_task_config.example.status])}"
  }
}

run "converged_plan_routine_maintenance_task_config" {
  command = plan

  # Same inputs as the update run: the configuration must now be converged, so
  # planning again changes nothing and keeps the same locator.
  variables {
    configure_threshold = 85
    configure_limit     = 200
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.id == run.update_routine_maintenance_task_config.routine_maintenance_task_config_id
    error_message = "the converged plan should keep the resource ${run.update_routine_maintenance_task_config.routine_maintenance_task_config_id}, got: ${tencentcloud_ckafka_routine_maintenance_task_config.example.id}"
  }

  assert {
    condition     = tencentcloud_ckafka_routine_maintenance_task_config.example.configure_threshold == 85 && tencentcloud_ckafka_routine_maintenance_task_config.example.configure_limit == 200
    error_message = "the converged plan should keep configure_threshold=85 and configure_limit=200, got: ${jsonencode([tencentcloud_ckafka_routine_maintenance_task_config.example.configure_threshold, tencentcloud_ckafka_routine_maintenance_task_config.example.configure_limit])}"
  }
}

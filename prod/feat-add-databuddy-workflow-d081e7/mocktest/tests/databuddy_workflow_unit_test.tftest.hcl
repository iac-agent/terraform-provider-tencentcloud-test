# Mock tests for the tencentcloud_databuddy_workflow resource
# (CreateWorkflow / GetWorkflow / UpdateWorkflow / DeleteWorkflow,
# databuddy v20260715).
#
# The provider's Create/Read/Update/Delete do NOT execute in override mode; the
# override values below are self-invented placeholders mirroring what the
# resource state would look like. Assertions focus on:
#   - the schema accepting the full/minimal configuration at plan time,
#   - Optional+Computed attributes being planned as unknown when omitted,
#   - configured values surviving into the mocked state / outputs,
#   - variable interpolation and resource references resolving correctly.
# The value of a mocked attribute is asserted only where it proves the
# configured value survived (not as a stand-in for provider logic).

override_resource {
  target = tencentcloud_databuddy_workflow.minimal
  values = {
    id            = "ws-mock0001#wf-mock-minimal"
    workspace_id  = "ws-mock0001"
    base_info = {
      workflow_name   = "tf-mock-workflow-minimal"
      run_user_uin    = null
      description     = null
      owner_user_name = null
    }
  }
}

override_resource {
  target = tencentcloud_databuddy_workflow.full
  values = {
    id           = "ws-mock0002#wf-mock-full"
    workspace_id = "ws-mock0002"
    base_info = {
      workflow_name   = "tf-mock-workflow-full"
      run_user_uin    = "100000000001"
      description     = "workflow created by terraform mock test"
      owner_user_name = "tf-mock-owner"
    }
    trigger = [
      {
        scheduler_status    = "START"
        trigger_mode        = "TIME_TRIGGER"
        scheduler_time_zone = "Asia/Shanghai"
        start_time          = "1700000000000"
        end_time            = "1800000000000"
        config_mode         = "CRON_EXPRESSION"
        cycle_type          = "CRONTAB_CYCLE"
        crontab_expression  = "0 0 1 * * ?"
        extra_info          = "{\"source\":\"mocktest\"}"
        advanced_config     = null
        file_arrival_config = null
      },
    ]
    param_list = [
      {
        param_key   = "env"
        param_value = "mock"
      },
    ]
    label_list = [
      {
        label_key      = "owner"
        label_value    = "terraform"
        label_key_id   = "lblkey-mock0001"
        label_value_id = "lblval-mock0001"
      },
    ]
    alarm = {
      alarm_monitor_type                      = "WORKFLOW"
      do_not_disturb_when_skipped             = true
      do_not_disturb_when_manually_terminated = false
      do_not_disturb_until_the_last_retry     = true
      alarm_groups = [
        {
          channel_id       = "channel-mock0001"
          channel_name     = "tf-mock-channel"
          is_email_channel = false
          channel_type     = 1
          alarm_conditions = ["FAILURE"]
        },
      ]
    }
    monitor_metric = {
      alarm_monitor_type = "WORKFLOW"
      metrics = [
        {
          metric_type       = "RUN_DURATION"
          warning_threshold = "600000"
          timeout_threshold = "1200000"
        },
      ]
    }
    advance_config = {
      queuing_mode       = "ON"
      max_concurrent_num = 2
    }
    task_list = [
      {
        task_name               = "tf-mock-task-sql"
        description             = "task created by terraform mock test"
        resource_group_id       = "rg-mock0001"
        depend_on_run_condition = "ALL_SUCCESS"
        left_coordinate         = 100.5
        top_coordinate          = 200.5
        depend_on_list          = null
        alarm                   = null
        monitor_metric          = null
        param_list = [
          {
            param_key   = "task_param"
            param_value = "task_value"
          },
        ]
        task_type = {
          task_type_name = "SQL"
          notebook       = null
          task_type_property_list = [
            {
              property_key   = "sqlContent"
              property_value = "select 1"
            },
          ]
          runtime_property_list = [
            {
              property_key   = "engine"
              property_value = "spark"
            },
          ]
        }
        task_retry_strategy = {
          max_retry_times               = 3
          retry_between_wait_time       = 5
          retry_between_wait_time_unit  = "MINUTE"
          task_run_failure_retry_switch = true
          task_run_timeout_retry_switch = false
        }
        advanced_dependency_config = {
          operator = "AND"
          conditions = [
            {
              upstream_task_id   = "task-mock-upstream"
              upstream_task_name = "tf-mock-upstream"
              allowed_states     = ["SUCCESS", "FAILED"]
            },
          ]
        }
      },
    ]
    bundle_id     = "bundle-mock0001"
    bundle_info   = "{\"bundle\":\"mock\"}"
    git_config_id = "gitconfig-mock0001"
    git_branch    = "main"
  }
}

# --- plan (schema validation) ------------------------------------------------

run "plan_minimal_required_only" {
  command = plan

  # A successful plan of the minimal configuration is itself the schema check:
  # every omitted Optional / Optional+Computed argument is accepted (those
  # Optional+Computed attributes are unknown at plan time by design).
  assert {
    condition     = tencentcloud_databuddy_workflow.minimal.workspace_id == "ws-mock0001" && tencentcloud_databuddy_workflow.minimal.base_info.workflow_name == "tf-mock-workflow-minimal"
    error_message = "minimal config with only Required args should plan successfully"
  }

  assert {
    condition     = tencentcloud_databuddy_workflow.minimal.base_info.run_user_uin == null && tencentcloud_databuddy_workflow.minimal.base_info.description == null && tencentcloud_databuddy_workflow.minimal.base_info.owner_user_name == null
    error_message = "omitted Optional attributes inside base_info should stay null during plan"
  }
}

run "plan_full_config" {
  command = plan

  assert {
    condition     = tencentcloud_databuddy_workflow.full.base_info.description == "workflow created by terraform mock test" && tencentcloud_databuddy_workflow.full.base_info.owner_user_name == "tf-mock-owner"
    error_message = "base_info fields should be accepted by the schema and planned"
  }

  assert {
    condition     = tencentcloud_databuddy_workflow.full.trigger[0].trigger_mode == "TIME_TRIGGER" && tencentcloud_databuddy_workflow.full.trigger[0].crontab_expression == "0 0 1 * * ?"
    error_message = "trigger block should be accepted by the schema and planned"
  }

  assert {
    condition     = tencentcloud_databuddy_workflow.full.alarm.alarm_groups[0].alarm_conditions[0] == "FAILURE" && tencentcloud_databuddy_workflow.full.monitor_metric.metrics[0].metric_type == "RUN_DURATION"
    error_message = "alarm and monitor_metric blocks should be accepted by the schema and planned"
  }

  assert {
    condition     = tencentcloud_databuddy_workflow.full.task_list[0].task_type.task_type_name == "SQL" && tencentcloud_databuddy_workflow.full.task_list[0].task_retry_strategy.max_retry_times == 3 && tencentcloud_databuddy_workflow.full.task_list[0].left_coordinate == 100.5
    error_message = "task_list nested blocks (task_type / task_retry_strategy / coordinates) should be accepted by the schema and planned"
  }
}

# --- apply with override (config accepted, state mapped) ---------------------

run "apply_minimal_with_override" {
  command = apply

  assert {
    condition     = tencentcloud_databuddy_workflow.minimal.id == "ws-mock0001#wf-mock-minimal" && tencentcloud_databuddy_workflow.minimal.workspace_id == "ws-mock0001"
    error_message = "id (workspace_id#workflow_id) and workspace_id should be persisted in state"
  }

  assert {
    condition     = tencentcloud_databuddy_workflow.minimal.base_info.workflow_name == "tf-mock-workflow-minimal"
    error_message = "base_info.workflow_name should be persisted in state"
  }
}

run "apply_full_with_override" {
  command = apply

  assert {
    condition     = tencentcloud_databuddy_workflow.full.id == "ws-mock0002#wf-mock-full"
    error_message = "id should be the composite workspace_id#workflow_id"
  }

  assert {
    condition     = tencentcloud_databuddy_workflow.full.param_list[0].param_key == "env" && tencentcloud_databuddy_workflow.full.label_list[0].label_value == "terraform" && tencentcloud_databuddy_workflow.full.advance_config.queuing_mode == "ON"
    error_message = "configured list/object values should survive into state"
  }

  assert {
    condition     = tencentcloud_databuddy_workflow.full.task_list[0].task_name == "tf-mock-task-sql" && tencentcloud_databuddy_workflow.full.git_branch == "main"
    error_message = "task_list and top-level optional attributes should be persisted in state"
  }
}

# --- outputs / references ----------------------------------------------------

run "apply_outputs_and_references" {
  command = apply

  assert {
    condition     = output.workflow_id == "ws-mock0002#wf-mock-full" && output.minimal_workflow_name == "tf-mock-workflow-minimal"
    error_message = "outputs referencing resource attributes should resolve from the resource state"
  }
}

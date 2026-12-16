provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_databuddy_workflow with only the Required arguments
# (workspace_id + base_info.workflow_name). All other attributes are Optional
# and must be accepted as omitted by the provider schema.
resource "tencentcloud_databuddy_workflow" "minimal" {
  workspace_id = "ws-mock0001"

  base_info = {
    workflow_name = "tf-mock-workflow-minimal"
  }
}

# tencentcloud_databuddy_workflow exercising the full schema surface:
# base_info / trigger / param_list / label_list / alarm / monitor_metric /
# advance_config / task_list and the top-level Optional+Computed attributes.
resource "tencentcloud_databuddy_workflow" "full" {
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
    alarm_monitor_type = "WORKFLOW"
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

      param_list = [
        {
          param_key   = "task_param"
          param_value = "task_value"
        },
      ]

      task_type = {
        task_type_name = "SQL"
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
        max_retry_times                = 3
        retry_between_wait_time        = 5
        retry_between_wait_time_unit   = "MINUTE"
        task_run_failure_retry_switch  = true
        task_run_timeout_retry_switch  = false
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

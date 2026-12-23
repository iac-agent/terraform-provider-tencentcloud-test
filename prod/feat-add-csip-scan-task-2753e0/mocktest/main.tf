provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_csip_scan_task is a Framework action: a one-time
# CreateScanTask (immediate detection) invocation. It holds no state and has
# no referenceable output attributes (TaskID is not exposed). Terraform 1.14+
# declares actions with `action` blocks; they are invoked during apply when a
# managed resource triggers them through lifecycle.action_trigger (see the
# terraform_data blocks below).

# Full configuration: every optional input attribute of the action schema
# (member_id, task_mode, rule_ids, standard_ids) is exercised.
action "tencentcloud_csip_scan_task" "full_scan" {
  config {
    member_id    = ["mem-6wfo0fzks3"]
    task_mode    = 3
    rule_ids     = ["tc_003", "tc_008"]
    standard_ids = [3, 5]
  }
}

# Minimal configuration: all schema attributes are Optional, so an empty
# config must be accepted by the provider schema during plan/apply.
action "tencentcloud_csip_scan_task" "default_scan" {
  config {}
}

# Built-in trigger resource: creating it invokes the full_scan action above.
resource "terraform_data" "full_scan" {
  input = "create csip scan task with full config"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_csip_scan_task.full_scan]
      on_failure = halt
    }
  }
}

# Built-in trigger resource: creating it invokes the default_scan action above.
resource "terraform_data" "default_scan" {
  input = "create csip scan task with default config"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_csip_scan_task.default_scan]
      on_failure = halt
    }
  }
}

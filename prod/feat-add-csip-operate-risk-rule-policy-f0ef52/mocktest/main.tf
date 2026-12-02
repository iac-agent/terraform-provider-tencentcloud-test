provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_csip_operate_risk_rule_policy is a Framework action: a one-time
# enable/disable operation on existing custom risk rules. It holds no state
# and has no output attributes. Terraform 1.14+ declares actions with `action`
# blocks; they are invoked during apply when a managed resource triggers them
# through lifecycle.action_trigger (see terraform_data below), or explicitly
# with `terraform apply -invoke=action.<type>.<label>`.

# Enable two specific custom risk rules.
action "tencentcloud_csip_operate_risk_rule_policy" "enable_rules" {
  config {
    operate_type = "enable"
    rule_ids     = ["csip-rule-001", "csip-rule-002"]
    check_all    = false
    member_id    = ["mem-6wfo0fzks3"]
    user_app_id  = 14323111
  }
}

# Disable every custom risk rule of the member account.
action "tencentcloud_csip_operate_risk_rule_policy" "disable_all" {
  config {
    operate_type = "disable"
    check_all    = true
    member_id    = ["mem-6wfo0fzks3"]
  }
}

# Built-in trigger resource: creating it invokes the enable action above.
resource "terraform_data" "enable_rules" {
  input = "enable csip custom risk rules"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_csip_operate_risk_rule_policy.enable_rules]
      on_failure = halt
    }
  }
}

# Built-in trigger resource: creating it invokes the disable-all action above.
resource "terraform_data" "disable_all" {
  input = "disable all csip custom risk rules"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_csip_operate_risk_rule_policy.disable_all]
      on_failure = halt
    }
  }
}

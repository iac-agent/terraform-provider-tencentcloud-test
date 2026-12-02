provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

data "tencentcloud_user_info" "this" {}

locals {
  # var.rule_ids arrives as a comma-separated string (plain TF_VAR_* string
  # injection); split, trim and drop empties into the rule ID collection.
  rule_id_list = [for id in split(",", var.rule_ids) : trimspace(id) if trimspace(id) != ""]

  # user_app_id is derivable from the executing credentials: default to the
  # AppID of the account the injected AK/SK belongs to.
  user_app_id = coalesce(var.user_app_id, tonumber(data.tencentcloud_user_info.this.app_id))
}

# tencentcloud_csip_operate_risk_rule_policy is a Framework action: a one-time
# enable/disable operation (OperateRiskRulePolicy, CSIP 2022-11-21) on the
# EXISTING custom risk rules identified by rule_ids. An action holds no state
# and exposes no referenceable attributes, so the online verification is: the
# real cloud call succeeds (any API error halts the apply through
# on_failure = halt) and the action_trigger wiring fires it end to end.
#
# The test targets only the rules explicitly provided at execution time
# (check_all is never set to true, so nothing outside var.rule_ids is touched),
# and it creates no cloud resources: terraform_data triggers are destroyed by
# `terraform test` afterwards, leaving no residue behind.

# Case 1: enable the given custom risk rules (real cloud call).
action "tencentcloud_csip_operate_risk_rule_policy" "enable_rules" {
  config {
    operate_type = "enable"
    rule_ids     = local.rule_id_list
    check_all    = false
    user_app_id  = local.user_app_id
  }
}

# Case 2: disable the same rules afterwards (real cloud call). depends_on pins
# the enable -> disable ordering within the single apply.
action "tencentcloud_csip_operate_risk_rule_policy" "disable_rules" {
  config {
    operate_type = "disable"
    rule_ids     = local.rule_id_list
    check_all    = false
    user_app_id  = local.user_app_id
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

# Built-in trigger resource: creating it invokes the disable action above.
resource "terraform_data" "disable_rules" {
  input = "disable csip custom risk rules"

  depends_on = [terraform_data.enable_rules]

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_csip_operate_risk_rule_policy.disable_rules]
      on_failure = halt
    }
  }
}

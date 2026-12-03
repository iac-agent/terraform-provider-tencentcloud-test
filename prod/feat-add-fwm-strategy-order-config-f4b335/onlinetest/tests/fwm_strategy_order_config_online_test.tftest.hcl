# Online tests for the tencentcloud_fwm_strategy_order_config resource
# (ModifyStrategy write + DescribeStrategies read-back, fwm v2025-06-11).
#
# No override_resource / mock values are used: the run block applies the
# order configuration against the real cloud API and asserts the
# write-path state (the configuration values the cloud accepted).
#
# The order configuration of var.strategy_id is overwritten by the test
# apply; destroying the resource only removes it from state (the strategy
# itself lives and dies with its own lifecycle), so the test leaves no
# orphaned cloud resource.

run "apply_strategy_order_config" {
  command = apply

  assert {
    condition     = tencentcloud_fwm_strategy_order_config.order_config.id != ""
    error_message = "id should be a non-empty strategy_id locator after the real cloud apply"
  }

  assert {
    condition     = tencentcloud_fwm_strategy_order_config.order_config.id == var.strategy_id && tencentcloud_fwm_strategy_order_config.order_config.strategy_id == var.strategy_id
    error_message = "id and strategy_id should both be the strategy_id locator (config subtype)"
  }

  assert {
    condition     = tencentcloud_fwm_strategy_order_config.order_config.group_id == var.group_id
    error_message = "group_id should keep the configured rule group id after the real cloud apply"
  }

  assert {
    condition     = tencentcloud_fwm_strategy_order_config.order_config.sequence == var.sequence
    error_message = "sequence should keep the configured priority value after the real cloud apply"
  }

  assert {
    condition     = length(tencentcloud_fwm_strategy_order_config.order_config.receive_account) == length(var.receive_account)
    error_message = "receive_account should keep exactly the configured tenant uins"
  }

  assert {
    condition     = alltrue([for uin in var.receive_account : contains(tencentcloud_fwm_strategy_order_config.order_config.receive_account, uin)])
    error_message = "every configured tenant uin should be present in receive_account after the real cloud apply"
  }

  assert {
    condition     = length(tencentcloud_fwm_strategy_order_config.order_config.receive_group) == length(var.receive_group)
    error_message = "receive_group should keep exactly the configured account group ids"
  }

  assert {
    condition     = alltrue([for gid in var.receive_group : contains(tencentcloud_fwm_strategy_order_config.order_config.receive_group, gid)])
    error_message = "every configured account group id should be present in receive_group after the real cloud apply"
  }
}

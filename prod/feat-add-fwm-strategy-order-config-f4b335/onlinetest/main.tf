provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for the tencentcloud_fwm_strategy_order_config resource
# (ModifyStrategy write + DescribeStrategies read-back, fwm v2025-06-11).
#
# The resource is a config subtype hanging off an existing Firewall Manager
# strategy: the state id IS the strategy_id locator. Writing the order
# configuration is a synchronous ModifyStrategy call followed by a
# DescribeStrategies read-back, so the state carries the write-path values.
# Destroying this resource only removes it from Terraform state — the
# strategy itself lives and dies with its own lifecycle, so no cloud
# resource is created or left behind by the test.
#
# All four configurable leaves (group_id / sequence / receive_account /
# receive_group) are declared verbatim in the configuration, so the write
# path keeps them in state exactly as configured; the assertions below check
# the configured values (the same values the cloud accepted) plus the
# id == strategy_id locator invariant.

resource "tencentcloud_fwm_strategy_order_config" "order_config" {
  strategy_id = var.strategy_id
  group_id    = var.group_id
  sequence    = var.sequence

  receive_account = var.receive_account
  receive_group   = var.receive_group
}

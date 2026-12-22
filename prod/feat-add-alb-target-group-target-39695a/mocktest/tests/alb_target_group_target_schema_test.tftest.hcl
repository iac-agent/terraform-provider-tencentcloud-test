# Schema-level (plan) tests for tencentcloud_alb_target_group_target
# (alb v20251030). This file contains no override_resource block: the value
# under test is the provider schema itself, i.e. that the configuration is
# accepted and validated by the provider during plan.
#
# Authoritative attribute set: target_group_id / target_ip / port / weight
# (+ Computed id, timeouts block).

# Minimal config: only the Required attributes target_group_id / target_ip /
# port; the Optional+Computed weight is omitted and must not break the plan.
run "plan_minimal_only_required" {
  command = plan

  assert {
    condition     = tencentcloud_alb_target_group_target.minimal.target_group_id == "lbtg-mock001" && tencentcloud_alb_target_group_target.minimal.target_ip == "172.16.0.10" && tencentcloud_alb_target_group_target.minimal.port == 8080
    error_message = "plan should accept a config with only the Required attributes target_group_id/target_ip/port"
  }
}

# Full config: Required attributes plus the Optional weight.
run "plan_full_with_weight" {
  command = plan

  assert {
    condition     = tencentcloud_alb_target_group_target.full.target_group_id == "lbtg-mock002" && tencentcloud_alb_target_group_target.full.target_ip == "172.16.0.20" && tencentcloud_alb_target_group_target.full.port == 443
    error_message = "plan should keep the configured Required attributes of the full config"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.full.weight == 30
    error_message = "plan should accept and keep the Optional weight attribute"
  }
}

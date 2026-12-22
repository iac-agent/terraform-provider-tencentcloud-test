# Online test for tencentcloud_alb_target_group_target (alb v20251030):
# no mock override here, every assert checks what the real cloud returned.
#
# Prerequisites (filled in the 执行前置 step):
#   - target_group_id: an existing ALB target group (lbtg-xxxxxxxx)
#   - eni_id: an existing ENI in the same VPC; its primary IP is the backend
#
# `terraform test` destroys the managed target (RemoveTargetsFromTargetGroup)
# at the end of the run; the pre-existing target group and ENI are untouched.

run "apply_create_target" {
  command = apply

  # --- identity: composite id <target_group_id>#<target_ip>#<port> ---
  assert {
    condition     = can(regex("^lbtg-[0-9A-Za-z]+#[0-9]+\\.[0-9]+\\.[0-9]+\\.[0-9]+#[0-9]+$", tencentcloud_alb_target_group_target.example.id))
    error_message = "id should be `<target_group_id>#<target_ip>#<port>`, got: ${tencentcloud_alb_target_group_target.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.example.id == "${var.target_group_id}#${local.eni_primary_ip}#${var.port}"
    error_message = "id should be built from the given target group, ENI primary ip and port, got: ${tencentcloud_alb_target_group_target.example.id}"
  }

  # --- read-back of the addressing attributes ---
  assert {
    condition     = tencentcloud_alb_target_group_target.example.target_group_id == var.target_group_id
    error_message = "target_group_id should read back as ${var.target_group_id}, got: ${tencentcloud_alb_target_group_target.example.target_group_id}"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.example.target_ip == local.eni_primary_ip
    error_message = "target_ip should read back as the ENI primary ip ${local.eni_primary_ip}, got: ${tencentcloud_alb_target_group_target.example.target_ip}"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.example.port == var.port
    error_message = "port should read back as ${var.port}, got: ${tencentcloud_alb_target_group_target.example.port}"
  }

  # --- weight (Optional+Computed) is accepted by the cloud ---
  assert {
    condition     = tencentcloud_alb_target_group_target.example.weight == var.weight
    error_message = "weight should read back as ${var.weight}, got: ${tencentcloud_alb_target_group_target.example.weight}"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.example.weight >= 0 && tencentcloud_alb_target_group_target.example.weight <= 100
    error_message = "weight should stay within 0-100, got: ${tencentcloud_alb_target_group_target.example.weight}"
  }
}

# The only non-ForceNew attribute is weight: changing it must update the
# target in place (ModifyTargetsInTargetGroup), never replace it.
run "apply_update_weight" {
  command = apply

  variables {
    weight = 60
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.example.id == "${var.target_group_id}#${local.eni_primary_ip}#${var.port}"
    error_message = "a weight change must not replace the target, id should stay ${var.target_group_id}#${local.eni_primary_ip}#${var.port}, got: ${tencentcloud_alb_target_group_target.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.example.weight == 60
    error_message = "weight should read back as 60 after the in-place update, got: ${tencentcloud_alb_target_group_target.example.weight}"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.example.target_ip == local.eni_primary_ip
    error_message = "target_ip must stay unchanged by the weight update, got: ${tencentcloud_alb_target_group_target.example.target_ip}"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.example.port == var.port
    error_message = "port must stay unchanged by the weight update, got: ${tencentcloud_alb_target_group_target.example.port}"
  }
}

# Re-planning the very same configuration refreshes the state from the cloud:
# the read-back values must match the configuration, otherwise every future
# apply would report a permanent (fake) drift on the managed target.
run "plan_no_drift_after_update" {
  command = plan

  assert {
    condition     = tencentcloud_alb_target_group_target.example.id == "${var.target_group_id}#${local.eni_primary_ip}#${var.port}"
    error_message = "re-plan must keep the existing target id, got: ${tencentcloud_alb_target_group_target.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.example.weight == 60
    error_message = "after refresh the cloud weight should still be 60, got: ${tencentcloud_alb_target_group_target.example.weight}"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.example.target_ip == local.eni_primary_ip
    error_message = "after refresh target_ip should still be ${local.eni_primary_ip}, got: ${tencentcloud_alb_target_group_target.example.target_ip}"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.example.port == var.port
    error_message = "port must stay ${var.port} on re-plan, got: ${tencentcloud_alb_target_group_target.example.port}"
  }
}

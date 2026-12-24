# Online test for tencentcloud_alb_target_group (alb v20251030):
# no mock override here, every assert checks what the real cloud returned.
#
# Prerequisites (filled in the 执行前置 step):
#   - vpc_id: an existing VPC (vpc-xxxxxxxx); when empty the test self-creates
#     a dedicated free VPC.
#
# `terraform test` destroys the managed target group (DeleteTargetGroups +
# DescribeAsyncJobs polling) and the self-created VPC at the end of the run.

run "create_and_read" {
  command = apply

  # --- identity ---
  assert {
    condition     = can(regex("^lbtg-[0-9A-Za-z]+$", tencentcloud_alb_target_group.example.id))
    error_message = "target group id should be lbtg-prefixed, got: ${tencentcloud_alb_target_group.example.id}"
  }

  # --- required attributes read back ---
  assert {
    condition     = tencentcloud_alb_target_group.example.target_type == var.target_type
    error_message = "target_type should read back as ${var.target_type}, got: ${tencentcloud_alb_target_group.example.target_type}"
  }

  assert {
    condition     = tencentcloud_alb_target_group.example.vpc_id == local.target_group_vpc_id
    error_message = "vpc_id should read back as ${local.target_group_vpc_id}, got: ${tencentcloud_alb_target_group.example.vpc_id}"
  }

  # --- configured optional attributes read back ---
  assert {
    condition     = tencentcloud_alb_target_group.example.target_group_name == var.target_group_name
    error_message = "target_group_name should read back as ${var.target_group_name}, got: ${tencentcloud_alb_target_group.example.target_group_name}"
  }

  # --- Optional+Computed leaves left unset: the documented cloud defaults
  # must be read back, otherwise every later plan would report a fake drift.
  assert {
    condition     = tencentcloud_alb_target_group.example.protocol == "HTTP"
    error_message = "protocol left unset should take the cloud default HTTP, got: ${tencentcloud_alb_target_group.example.protocol}"
  }

  assert {
    condition     = tencentcloud_alb_target_group.example.scheduler_algorithm == "wrr"
    error_message = "scheduler_algorithm left unset should take the cloud default wrr, got: ${tencentcloud_alb_target_group.example.scheduler_algorithm}"
  }

  assert {
    condition     = tencentcloud_alb_target_group.example.keepalive_enabled == false
    error_message = "keepalive_enabled left unset should default to false, got: ${tencentcloud_alb_target_group.example.keepalive_enabled}"
  }

  # --- nested objects read back ---
  assert {
    condition     = tencentcloud_alb_target_group.example.health_check_config.health_check_enabled == false
    error_message = "health_check_enabled should read back as false (configured), got: ${tencentcloud_alb_target_group.example.health_check_config.health_check_enabled}"
  }

  assert {
    condition     = tencentcloud_alb_target_group.example.sticky_session_config.sticky_session_enabled == false
    error_message = "sticky_session_enabled should read back as false (configured), got: ${tencentcloud_alb_target_group.example.sticky_session_config.sticky_session_enabled}"
  }

  # --- tags read back ---
  assert {
    condition     = contains([for t in tencentcloud_alb_target_group.example.tags : t.tag_key], "createdBy")
    error_message = "the configured tag key createdBy should be read back, got: ${[for t in tencentcloud_alb_target_group.example.tags : t.tag_key]}"
  }
}

# target_group_name and scheduler_algorithm are covered by
# ModifyTargetGroupAttributes: changing them must update the target group in
# place (ModifyTargetGroupAttributes), never replace it.
run "update_name_and_scheduler" {
  command = apply

  variables {
    target_group_name   = "ai-online-p0y9tq-tg-renamed"
    scheduler_algorithm = "wlc"
  }

  assert {
    condition     = can(regex("^lbtg-[0-9A-Za-z]+$", tencentcloud_alb_target_group.example.id))
    error_message = "target group id should stay lbtg-prefixed after the update, got: ${tencentcloud_alb_target_group.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_target_group.example.target_group_name == "ai-online-p0y9tq-tg-renamed"
    error_message = "target_group_name should read back as ai-online-p0y9tq-tg-renamed after the in-place update, got: ${tencentcloud_alb_target_group.example.target_group_name}"
  }

  assert {
    condition     = tencentcloud_alb_target_group.example.scheduler_algorithm == "wlc"
    error_message = "scheduler_algorithm should read back as wlc after the in-place update, got: ${tencentcloud_alb_target_group.example.scheduler_algorithm}"
  }

  assert {
    condition     = tencentcloud_alb_target_group.example.vpc_id == local.target_group_vpc_id
    error_message = "vpc_id must stay unchanged by the update, got: ${tencentcloud_alb_target_group.example.vpc_id}"
  }
}

# The health check config is updatable too: flipping health_check_enabled to
# true with health_check_protocol = TCP needs no health_check_host (a TCP probe
# carries no HTTP Host header) and must be applied by
# ModifyTargetGroupAttributes without recreating the target group.
run "update_health_check_to_tcp" {
  command = apply

  variables {
    health_check_enabled  = true
    health_check_protocol = "TCP"
  }

  assert {
    condition     = can(regex("^lbtg-[0-9A-Za-z]+$", tencentcloud_alb_target_group.example.id))
    error_message = "target group id should stay lbtg-prefixed after the health check update, got: ${tencentcloud_alb_target_group.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_target_group.example.health_check_config.health_check_enabled == true
    error_message = "health_check_enabled should read back as true after the update, got: ${tencentcloud_alb_target_group.example.health_check_config.health_check_enabled}"
  }

  assert {
    condition     = tencentcloud_alb_target_group.example.health_check_config.health_check_protocol == "TCP"
    error_message = "health_check_protocol should read back as TCP after the update, got: ${tencentcloud_alb_target_group.example.health_check_config.health_check_protocol}"
  }

  # The previous updates must survive the health check change.
  assert {
    condition     = tencentcloud_alb_target_group.example.target_group_name == "ai-online-p0y9tq-tg-renamed" && tencentcloud_alb_target_group.example.scheduler_algorithm == "wlc"
    error_message = "name/scheduler changes must survive the health check update, got: ${tencentcloud_alb_target_group.example.target_group_name} / ${tencentcloud_alb_target_group.example.scheduler_algorithm}"
  }
}

# Re-planning the final configuration refreshes the state from the cloud: the
# read-back values must match, otherwise every future apply would report a
# permanent (fake) drift on the managed target group.
run "plan_no_drift" {
  command = plan

  assert {
    condition     = can(regex("^lbtg-[0-9A-Za-z]+$", tencentcloud_alb_target_group.example.id))
    error_message = "re-plan must keep the existing target group id, got: ${tencentcloud_alb_target_group.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_target_group.example.target_group_name == "ai-online-p0y9tq-tg-renamed"
    error_message = "after refresh target_group_name should still be ai-online-p0y9tq-tg-renamed, got: ${tencentcloud_alb_target_group.example.target_group_name}"
  }

  assert {
    condition     = tencentcloud_alb_target_group.example.scheduler_algorithm == "wlc"
    error_message = "after refresh scheduler_algorithm should still be wlc, got: ${tencentcloud_alb_target_group.example.scheduler_algorithm}"
  }

  assert {
    condition     = tencentcloud_alb_target_group.example.health_check_config.health_check_enabled == true && tencentcloud_alb_target_group.example.health_check_config.health_check_protocol == "TCP"
    error_message = "after refresh the health check should still be enabled with TCP, got: ${tencentcloud_alb_target_group.example.health_check_config.health_check_enabled} / ${tencentcloud_alb_target_group.example.health_check_config.health_check_protocol}"
  }

  assert {
    condition     = tencentcloud_alb_target_group.example.vpc_id == local.target_group_vpc_id
    error_message = "after refresh vpc_id should still be ${local.target_group_vpc_id}, got: ${tencentcloud_alb_target_group.example.vpc_id}"
  }
}

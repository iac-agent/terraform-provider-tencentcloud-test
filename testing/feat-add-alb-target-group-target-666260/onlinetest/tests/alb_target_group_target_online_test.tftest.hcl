# Online test for tencentcloud_alb_target_group_target
# (AddTargetsToTargetGroup / DescribeTargetGroupTargets /
# RemoveTargetsFromTargetGroup, ALB 2025-10-30).
#
# No override_resource and no mock data here: `terraform test` runs against the
# real cloud and every assert below checks values returned by
# AddTargetsToTargetGroup and by the DescribeTargetGroupTargets read-back of the
# executing account.
#
# Only one target (backend service) is added to an existing target group whose
# id / backend IP are injected as variables (the provider does not manage
# new-generation ALB target groups yet). `terraform test` removes that target
# again with RemoveTargetsFromTargetGroup at the end of the run, so nothing is
# left behind and no pre-existing target of the group is touched.

run "apply_alb_target_group_target" {
  command = apply

  # --- composite state id resolved from the post-bind read-back ---
  assert {
    condition     = tencentcloud_alb_target_group_target.example.id != "" && tencentcloud_alb_target_group_target.example.id != null
    error_message = "id should be the non-empty composite id target_group_id#target_id#port, got: ${tencentcloud_alb_target_group_target.example.id}"
  }

  assert {
    condition     = length(split("#", tencentcloud_alb_target_group_target.example.id)) == 3
    error_message = "the id should have exactly three segments: target_group_id#target_id#port, got: ${tencentcloud_alb_target_group_target.example.id}"
  }

  assert {
    condition     = split("#", tencentcloud_alb_target_group_target.example.id)[0] == var.target_group_id
    error_message = "the first id segment should be the target group id ${var.target_group_id}, got: ${tencentcloud_alb_target_group_target.example.id}"
  }

  # The second segment is the cloud-side target id: it is not known at plan time
  # and can only come from the DescribeTargetGroupTargets read-back (format
  # ins-xxxxxxxx for a CVM backend of an Instance target group).
  assert {
    condition     = length(split("#", tencentcloud_alb_target_group_target.example.id)[1]) > 0 && can(regex("^[a-z]+-[0-9A-Za-z]+$", split("#", tencentcloud_alb_target_group_target.example.id)[1]))
    error_message = "the second id segment should be the cloud-side target id read back from DescribeTargetGroupTargets, got: ${tencentcloud_alb_target_group_target.example.id}"
  }

  assert {
    condition     = tonumber(split("#", tencentcloud_alb_target_group_target.example.id)[2]) == var.target_port
    error_message = "the last id segment should be the configured port ${var.target_port}, got: ${tencentcloud_alb_target_group_target.example.id}"
  }

  # --- arguments echoed back by the read API ---
  assert {
    condition     = tencentcloud_alb_target_group_target.example.target_group_id == var.target_group_id
    error_message = "target_group_id should echo the configured target group, got: ${tencentcloud_alb_target_group_target.example.target_group_id}"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.example.target_ip == var.target_ip
    error_message = "target_ip should be read back as ${var.target_ip}, got: ${tencentcloud_alb_target_group_target.example.target_ip}"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.example.port == var.target_port
    error_message = "port should be read back as ${var.target_port}, got: ${tencentcloud_alb_target_group_target.example.port}"
  }

  # weight is Optional+Computed, so this proves the value sent to
  # AddTargetsToTargetGroup was applied: the API default is 10 and var.weight
  # defaults to 20.
  assert {
    condition     = tencentcloud_alb_target_group_target.example.weight == var.weight
    error_message = "weight should be read back as ${var.weight} (API default is 10), got: ${jsonencode(tencentcloud_alb_target_group_target.example.weight)}"
  }
}

run "refresh_alb_target_group_target" {
  command = apply

  # Re-applying the same configuration exercises the Read path
  # (DescribeTargetGroupTargets): a refresh that disagrees with the
  # configuration would show up as a diff. Everything is RequiresReplace, so a
  # spurious diff here would delete and re-add the target — hence the id must
  # stay stable.
  assert {
    condition     = tencentcloud_alb_target_group_target.example.id == run.apply_alb_target_group_target.target_id
    error_message = "a refresh must keep the same target, expected ${run.apply_alb_target_group_target.target_id}, got: ${tencentcloud_alb_target_group_target.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.example.target_group_id == var.target_group_id && tencentcloud_alb_target_group_target.example.target_ip == var.target_ip
    error_message = "target_group_id/target_ip should be unchanged by the refresh, got: ${jsonencode([tencentcloud_alb_target_group_target.example.target_group_id, tencentcloud_alb_target_group_target.example.target_ip])}"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.example.port == var.target_port && tencentcloud_alb_target_group_target.example.weight == var.weight
    error_message = "port/weight should be unchanged by the refresh (a drift would force a replacement of the target), got: ${jsonencode([tencentcloud_alb_target_group_target.example.port, tencentcloud_alb_target_group_target.example.weight])}"
  }
}

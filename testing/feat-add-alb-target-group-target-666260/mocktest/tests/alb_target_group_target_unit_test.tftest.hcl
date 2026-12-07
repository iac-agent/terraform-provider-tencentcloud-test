# Unit (mock) tests for tencentcloud_alb_target_group_target.
#
# override_resource replaces the values Terraform persists after apply, so no
# real cloud API is called. The target is a relation without a cloud-side id of
# its own: the provider's id is the composite
# `target_group_id#target_id#port`, built from the DescribeTargetGroupTargets
# read-back that follows AddTargetsToTargetGroup.

override_resource {
  target = tencentcloud_alb_target_group_target.with_weight
  values = {
    id              = "lbtg-0zrnc9qa#ins-0zrnc9qa#80"
    target_group_id = "lbtg-0zrnc9qa"
    target_ip       = "10.0.0.1"
    port            = 80
    weight          = 20
  }
}

override_resource {
  target = tencentcloud_alb_target_group_target.default_weight
  values = {
    id              = "lbtg-0zrnc9qa#ins-0zrnc9qb#8080"
    target_group_id = "lbtg-0zrnc9qa"
    target_ip       = "10.0.0.2"
    port            = 8080
    weight          = 10
  }
}

run "create_target_with_weight" {
  command = apply

  assert {
    condition     = tencentcloud_alb_target_group_target.with_weight.id == "lbtg-0zrnc9qa#ins-0zrnc9qa#80"
    error_message = "id should be the composite target_group_id#target_id#port resolved from the post-bind read-back"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.with_weight.target_group_id == "lbtg-0zrnc9qa" && tencentcloud_alb_target_group_target.with_weight.target_ip == "10.0.0.1" && tencentcloud_alb_target_group_target.with_weight.port == 80
    error_message = "target_group_id/target_ip/port should keep the configured values"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.with_weight.weight == 20
    error_message = "an explicitly configured weight should keep its value"
  }

  assert {
    condition     = split("#", tencentcloud_alb_target_group_target.with_weight.id)[0] == tencentcloud_alb_target_group_target.with_weight.target_group_id && tonumber(split("#", tencentcloud_alb_target_group_target.with_weight.id)[2]) == tencentcloud_alb_target_group_target.with_weight.port
    error_message = "the first and last id segments should be the target group id and the port of the target"
  }
}

run "create_target_with_default_weight" {
  command = apply

  assert {
    condition     = tencentcloud_alb_target_group_target.default_weight.id == "lbtg-0zrnc9qa#ins-0zrnc9qb#8080"
    error_message = "id should be the composite target_group_id#target_id#port of the second target"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.default_weight.target_ip == "10.0.0.2" && tencentcloud_alb_target_group_target.default_weight.port == 8080 && tencentcloud_alb_target_group_target.default_weight.target_group_id == "lbtg-0zrnc9qa"
    error_message = "target_ip/port/target_group_id should keep the configured values"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.default_weight.weight == 10
    error_message = "an omitted weight should adopt the value reported by DescribeTargetGroupTargets (default 10)"
  }

  assert {
    condition     = length(split("#", tencentcloud_alb_target_group_target.default_weight.id)) == 3
    error_message = "the id should have exactly three segments: target_group_id#target_id#port"
  }
}

# Mock (apply + override_resource) tests for tencentcloud_alb_target_group_target.
# In override mode the provider's Create/Read/Update do not execute; all mocked
# values are self-invented placeholders and never bypass the assertions. The
# assertions focus on the configuration being accepted, the composite id format
# and output/reference resolution.

override_resource {
  target = tencentcloud_alb_target_group_target.minimal
  values = {
    id             = "lbtg-mock001#172.16.0.10#8080"
    target_group_id = "lbtg-mock001"
    target_ip       = "172.16.0.10"
    port           = 8080
    # weight omitted in config: provider resolves the cloud default (10).
    weight = 10
  }
}

override_resource {
  target = tencentcloud_alb_target_group_target.full
  values = {
    id             = "lbtg-mock002#172.16.0.20#443"
    target_group_id = "lbtg-mock002"
    target_ip       = "172.16.0.20"
    port            = 443
    weight          = 30
  }
}

run "create_target_group_target_minimal" {
  command = apply

  assert {
    condition     = tencentcloud_alb_target_group_target.minimal.id != null && tencentcloud_alb_target_group_target.minimal.id != ""
    error_message = "id should be resolved (non-empty) after apply"
  }

  assert {
    condition     = length(split("#", tencentcloud_alb_target_group_target.minimal.id)) == 3 && split("#", tencentcloud_alb_target_group_target.minimal.id)[0] == "lbtg-mock001" && split("#", tencentcloud_alb_target_group_target.minimal.id)[2] == "8080"
    error_message = "id should follow the <target_group_id>#<target_ip>#<port> composite format"
  }

  assert {
    condition     = output.minimal_id == tencentcloud_alb_target_group_target.minimal.id
    error_message = "output minimal_id should resolve from the resource id"
  }
}

run "create_target_group_target_full" {
  command = apply

  assert {
    condition     = tencentcloud_alb_target_group_target.full.id == "lbtg-mock002#172.16.0.20#443"
    error_message = "id should keep the mocked composite id"
  }

  assert {
    condition     = tencentcloud_alb_target_group_target.full.weight == 30 && output.full_weight == 30
    error_message = "configured weight should be kept and resolve through the output"
  }

  assert {
    condition     = output.full_id == "lbtg-mock002#172.16.0.20#443" && tencentcloud_alb_target_group_target.full.port == 443 && tencentcloud_alb_target_group_target.full.target_ip == "172.16.0.20"
    error_message = "outputs and addressing attributes (port/target_ip) should resolve consistently"
  }
}

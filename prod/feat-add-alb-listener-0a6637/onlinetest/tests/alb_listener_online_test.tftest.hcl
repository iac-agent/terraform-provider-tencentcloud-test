# Online tests for tencentcloud_alb_listener (ALB v20251030).
# `terraform test` runs these against the real cloud (no override_resource /
# mocks): every assert checks values returned by CreateListener and the
# DescribeListenerDetail read-back. load_balancer_id and target_group_id are
# dependency ids injected through TF_VAR_ at execution time. `terraform test`
# destroys both listeners at the end of the run, so nothing is left behind.

run "apply_create_listeners" {
  command = apply

  # --- listener 1: minimal (required arguments only + name) ---

  assert {
    condition     = length(split("#", tencentcloud_alb_listener.minimal.id)) == 2 && split("#", tencentcloud_alb_listener.minimal.id)[0] == var.load_balancer_id && can(regex("^lst-[0-9A-Za-z]+$", split("#", tencentcloud_alb_listener.minimal.id)[1]))
    error_message = "minimal listener state id should be <load_balancer_id>#<listener_id> with an lst- listener id, got: ${tencentcloud_alb_listener.minimal.id}"
  }

  assert {
    condition     = tencentcloud_alb_listener.minimal.load_balancer_id == var.load_balancer_id
    error_message = "minimal listener load_balancer_id should echo the configured load balancer, got: ${tencentcloud_alb_listener.minimal.load_balancer_id}"
  }

  assert {
    condition     = tencentcloud_alb_listener.minimal.listener_port == var.listener_port
    error_message = "minimal listener listener_port should match the configured port, got: ${tencentcloud_alb_listener.minimal.listener_port}"
  }

  assert {
    condition     = tencentcloud_alb_listener.minimal.listener_protocol == "HTTP"
    error_message = "minimal listener listener_protocol should be HTTP, got: ${tencentcloud_alb_listener.minimal.listener_protocol}"
  }

  assert {
    condition     = tencentcloud_alb_listener.minimal.listener_name == var.listener_name
    error_message = "minimal listener listener_name should match the configured name, got: ${tencentcloud_alb_listener.minimal.listener_name}"
  }

  assert {
    condition     = tencentcloud_alb_listener.minimal.default_actions[0].type == "TargetGroup"
    error_message = "minimal listener default action type should be TargetGroup, got: ${tencentcloud_alb_listener.minimal.default_actions[0].type}"
  }

  assert {
    condition     = tencentcloud_alb_listener.minimal.default_actions[0].target_group_config.target_groups[0].target_group_id == var.target_group_id
    error_message = "minimal listener default action should forward to the configured target group, got: ${jsonencode(tencentcloud_alb_listener.minimal.default_actions)}"
  }

  assert {
    condition     = tencentcloud_alb_listener.minimal.default_actions[0].target_group_config.target_groups[0].weight == 10
    error_message = "unconfigured target group weight should read back the cloud default 10, got: ${tencentcloud_alb_listener.minimal.default_actions[0].target_group_config.target_groups[0].weight}"
  }

  # --- listener 2: full optional attribute set ---

  assert {
    condition     = length(split("#", tencentcloud_alb_listener.full.id)) == 2 && split("#", tencentcloud_alb_listener.full.id)[0] == var.load_balancer_id && can(regex("^lst-[0-9A-Za-z]+$", split("#", tencentcloud_alb_listener.full.id)[1]))
    error_message = "full listener state id should be <load_balancer_id>#<listener_id> with an lst- listener id, got: ${tencentcloud_alb_listener.full.id}"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.listener_port == var.listener_port_full
    error_message = "full listener listener_port should match the configured port, got: ${tencentcloud_alb_listener.full.listener_port}"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.listener_name == var.listener_name_full
    error_message = "full listener listener_name should match the configured name, got: ${tencentcloud_alb_listener.full.listener_name}"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.gzip_enabled == false
    error_message = "full listener gzip_enabled should read back the configured false, got: ${tencentcloud_alb_listener.full.gzip_enabled}"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.idle_timeout == 60
    error_message = "full listener idle_timeout should read back the configured 60, got: ${tencentcloud_alb_listener.full.idle_timeout}"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.request_timeout == var.request_timeout
    error_message = "full listener request_timeout should read back the configured value, got: ${tencentcloud_alb_listener.full.request_timeout}"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.default_actions[0].target_group_config.target_groups[0].target_group_id == var.target_group_id
    error_message = "full listener default action should forward to the configured target group, got: ${jsonencode(tencentcloud_alb_listener.full.default_actions)}"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.default_actions[0].target_group_config.target_groups[0].weight == 20
    error_message = "full listener target group weight should read back the configured 20, got: ${tencentcloud_alb_listener.full.default_actions[0].target_group_config.target_groups[0].weight}"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.x_forwarded_for_config.x_forwarded_for_mode == "append"
    error_message = "full listener x_forwarded_for_config mode should read back the configured append, got: ${tencentcloud_alb_listener.full.x_forwarded_for_config.x_forwarded_for_mode}"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.x_forwarded_for_config.x_forwarded_for_host_enabled == true
    error_message = "full listener x_forwarded_for_config host header switch should read back the configured true, got: ${tencentcloud_alb_listener.full.x_forwarded_for_config.x_forwarded_for_host_enabled}"
  }

  assert {
    condition     = length(tencentcloud_alb_listener.full.tags) == 1 && tencentcloud_alb_listener.full.tags[0].tag_key == "createdBy" && tencentcloud_alb_listener.full.tags[0].tag_value == "tf-agentflow"
    error_message = "full listener tags should contain the createdBy=tf-agentflow tag, got: ${jsonencode(tencentcloud_alb_listener.full.tags)}"
  }
}

# Update path: ModifyListenerAttributes renames the full listener and changes
# its request_timeout in place (neither field is ForceNew). The minimal
# listener is untouched by this run.
run "update_listener_attributes" {
  command = apply

  variables {
    listener_name_full = "ai-online-0a6637-full-renamed"
    request_timeout    = 180
  }

  assert {
    condition     = tencentcloud_alb_listener.full.listener_name == "ai-online-0a6637-full-renamed"
    error_message = "full listener listener_name should read back the renamed value, got: ${tencentcloud_alb_listener.full.listener_name}"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.request_timeout == 180
    error_message = "full listener request_timeout should read back the updated 180, got: ${tencentcloud_alb_listener.full.request_timeout}"
  }

  assert {
    condition     = length(split("#", tencentcloud_alb_listener.full.id)) == 2 && split("#", tencentcloud_alb_listener.full.id)[0] == var.load_balancer_id && can(regex("^lst-[0-9A-Za-z]+$", split("#", tencentcloud_alb_listener.full.id)[1]))
    error_message = "full listener id must survive the in-place update unchanged in the <load_balancer_id>#<listener_id> form, got: ${tencentcloud_alb_listener.full.id}"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.listener_port == var.listener_port_full
    error_message = "full listener listener_port must stay unchanged by the in-place update, got: ${tencentcloud_alb_listener.full.listener_port}"
  }

  assert {
    condition     = tencentcloud_alb_listener.minimal.listener_name == var.listener_name
    error_message = "minimal listener must stay untouched by the update run, got: ${tencentcloud_alb_listener.minimal.listener_name}"
  }
}

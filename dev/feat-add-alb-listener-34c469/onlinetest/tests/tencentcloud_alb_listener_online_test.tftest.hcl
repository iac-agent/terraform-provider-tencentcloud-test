# Online tests for tencentcloud_alb_listener against the real cloud API.
# No override_resource / mock block: every assertion reads the value the
# provider stored after a real CreateListener / DescribeListenerDetail /
# ModifyListenerAttributes call. `terraform test` destroys the listener when
# the last run block finishes, so only the listener is created and removed —
# the load balancer and the target group referenced by id are never touched.

run "create_alb_listener_online" {
  command = apply

  # CreateListener returns ListenerId, which is the identity stored in `id`.
  assert {
    condition     = can(regex("^lst-[0-9a-zA-Z]+$", tencentcloud_alb_listener.example.id))
    error_message = "listener id should be the lst- prefixed id returned by the real CreateListener, got: ${tencentcloud_alb_listener.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.load_balancer_id == var.load_balancer_id
    error_message = "load_balancer_id should echo the configured load balancer, got: ${tencentcloud_alb_listener.example.load_balancer_id}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.listener_port == var.listener_port
    error_message = "listener_port should echo the configured port, got: ${tencentcloud_alb_listener.example.listener_port}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.listener_protocol == "HTTP"
    error_message = "listener_protocol should read back as HTTP, got: ${tencentcloud_alb_listener.example.listener_protocol}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.listener_name == var.listener_name
    error_message = "listener_name should read back from DescribeListenerDetail as the configured value, got: ${tencentcloud_alb_listener.example.listener_name}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.default_actions[0].type == "TargetGroup"
    error_message = "default_actions[0].type should be TargetGroup, got: ${tencentcloud_alb_listener.example.default_actions[0].type}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.default_actions[0].target_group_config.target_groups[0].target_group_id == var.target_group_id
    error_message = "default action should forward to the configured target group, got: ${tencentcloud_alb_listener.example.default_actions[0].target_group_config.target_groups[0].target_group_id}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.default_actions[0].target_group_config.target_group_sticky_session.enabled == true
    error_message = "target_group_sticky_session.enabled should be true"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.idle_timeout == var.idle_timeout
    error_message = "idle_timeout should read back as the configured value, got: ${tencentcloud_alb_listener.example.idle_timeout}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.request_timeout == 60
    error_message = "request_timeout should read back as 60, got: ${tencentcloud_alb_listener.example.request_timeout}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.gzip_enabled == true
    error_message = "gzip_enabled should read back as true, got: ${tencentcloud_alb_listener.example.gzip_enabled}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.x_forwarded_for_config.x_forwarded_for_mode == "append"
    error_message = "x_forwarded_for_config.x_forwarded_for_mode should read back as append, got: ${tencentcloud_alb_listener.example.x_forwarded_for_config.x_forwarded_for_mode}"
  }
}

# Second run block on the same state: listener_name and idle_timeout are both
# mutable in place (ModifyListenerAttributes, no RequiresReplace), so the
# listener must be updated instead of recreated.
run "update_alb_listener_online" {
  command = apply

  variables {
    listener_name = "tf-agentflow-listener-updated"
    idle_timeout  = 45
  }

  assert {
    condition     = can(regex("^lst-[0-9a-zA-Z]+$", tencentcloud_alb_listener.example.id))
    error_message = "listener id should still be a valid lst- id after the in-place update, got: ${tencentcloud_alb_listener.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.listener_name == var.listener_name
    error_message = "listener_name should be updated in place through the real ModifyListenerAttributes, got: ${tencentcloud_alb_listener.example.listener_name}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.idle_timeout == var.idle_timeout
    error_message = "idle_timeout should be updated in place through the real ModifyListenerAttributes, got: ${tencentcloud_alb_listener.example.idle_timeout}"
  }

  # Untouched attributes must survive the update unchanged.
  assert {
    condition     = tencentcloud_alb_listener.example.load_balancer_id == var.load_balancer_id && tencentcloud_alb_listener.example.listener_port == var.listener_port
    error_message = "load_balancer_id / listener_port should be untouched by the in-place update"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.default_actions[0].target_group_config.target_groups[0].target_group_id == var.target_group_id
    error_message = "the default action target group should survive the in-place update, got: ${tencentcloud_alb_listener.example.default_actions[0].target_group_config.target_groups[0].target_group_id}"
  }
}

# The state read back from the real API must match the last applied
# configuration, otherwise the next plan would propose changes again.
run "no_drift_plan_after_update" {
  command = plan

  variables {
    listener_name = "tf-agentflow-listener-updated"
    idle_timeout  = 45
  }

  assert {
    condition     = tencentcloud_alb_listener.example.listener_name == var.listener_name
    error_message = "listener_name read back from the real API should not produce a diff, got: ${tencentcloud_alb_listener.example.listener_name}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.idle_timeout == var.idle_timeout
    error_message = "idle_timeout read back from the real API should not produce a diff, got: ${tencentcloud_alb_listener.example.idle_timeout}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.request_timeout == 60 && tencentcloud_alb_listener.example.gzip_enabled == true
    error_message = "request_timeout / gzip_enabled should stay at the applied values"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.listener_port == var.listener_port && tencentcloud_alb_listener.example.listener_protocol == "HTTP"
    error_message = "listener_port / listener_protocol must not produce a replacement plan"
  }
}

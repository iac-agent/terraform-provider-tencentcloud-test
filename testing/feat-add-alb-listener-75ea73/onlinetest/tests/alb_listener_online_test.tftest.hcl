# Online test for tencentcloud_alb_listener (CreateListener / DescribeListeners
# / ModifyListenerAttributes / DeleteListener, ALB 2025-10-30).
#
# No override_resource and no mock data here: `terraform test` runs against the
# real cloud and every assert below checks values returned by CreateListener and
# by the DescribeListeners read-back of the executing account.
#
# Only the listener is created by main.tf; the parent ALB instance and the
# forwarding target group are injected as variables because the provider does
# not manage them yet. `terraform test` destroys the listener at the end of the
# run, so nothing is left behind.

run "apply_alb_listener" {
  command = apply

  # --- identity returned by CreateListener ---
  assert {
    condition     = tencentcloud_alb_listener.example.listener_id != "" && tencentcloud_alb_listener.example.listener_id != null
    error_message = "listener_id should be the non-empty id returned by CreateListener, got: ${tencentcloud_alb_listener.example.listener_id}"
  }

  assert {
    condition     = can(regex("^lst-[0-9A-Za-z]{8}$", tencentcloud_alb_listener.example.listener_id))
    error_message = "listener_id should be lst- followed by 8 alphanumeric characters, got: ${tencentcloud_alb_listener.example.listener_id}"
  }

  # The composite state id is parent first: <load_balancer_id>#<listener_id>.
  assert {
    condition     = tencentcloud_alb_listener.example.id == "${var.load_balancer_id}#${tencentcloud_alb_listener.example.listener_id}"
    error_message = "id should be the composite <load_balancer_id>#<listener_id>, got: ${tencentcloud_alb_listener.example.id}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.load_balancer_id == var.load_balancer_id
    error_message = "load_balancer_id should echo the configured load balancer, got: ${tencentcloud_alb_listener.example.load_balancer_id}"
  }

  # --- create arguments reported back by DescribeListeners ---
  assert {
    condition     = tencentcloud_alb_listener.example.listener_port == var.listener_port
    error_message = "listener_port should be read back as ${var.listener_port}, got: ${tencentcloud_alb_listener.example.listener_port}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.listener_protocol == "HTTP"
    error_message = "listener_protocol should be HTTP, got: ${tencentcloud_alb_listener.example.listener_protocol}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.listener_name == local.listener_name
    error_message = "listener_name should be read back from the cloud as ${local.listener_name}, got: ${tencentcloud_alb_listener.example.listener_name}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.gzip_enabled == true
    error_message = "gzip_enabled should be read back as true, got: ${jsonencode(tencentcloud_alb_listener.example.gzip_enabled)}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.idle_timeout == var.idle_timeout
    error_message = "idle_timeout should be read back as ${var.idle_timeout} (API default is 15, so this proves the configured value was applied), got: ${jsonencode(tencentcloud_alb_listener.example.idle_timeout)}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.request_timeout == var.request_timeout
    error_message = "request_timeout should be read back as ${var.request_timeout} (API default is 60), got: ${jsonencode(tencentcloud_alb_listener.example.request_timeout)}"
  }

  # --- default forwarding action: one target group with the configured weight ---
  assert {
    condition     = length(tencentcloud_alb_listener.example.default_actions) == 1
    error_message = "a listener supports exactly one default action, got: ${jsonencode(tencentcloud_alb_listener.example.default_actions)}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.default_actions[0].type == "TargetGroup"
    error_message = "default_actions[0].type should be TargetGroup, got: ${tencentcloud_alb_listener.example.default_actions[0].type}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.default_actions[0].target_group_config.target_groups[0].target_group_id == var.target_group_id
    error_message = "the default action should forward to ${var.target_group_id}, got: ${jsonencode(tencentcloud_alb_listener.example.default_actions[0].target_group_config.target_groups)}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.default_actions[0].target_group_config.target_groups[0].weight == 10
    error_message = "the default action target group weight should be 10, got: ${jsonencode(tencentcloud_alb_listener.example.default_actions[0].target_group_config.target_groups)}"
  }

  # --- tags sent at create time are reported back by DescribeListeners ---
  assert {
    condition     = anytrue([for t in tencentcloud_alb_listener.example.tags : t.tag_key == "createdBy" && t.tag_value == "tf-agentflow"])
    error_message = "the createdBy=tf-agentflow tag should be read back, got: ${jsonencode(tencentcloud_alb_listener.example.tags)}"
  }
}

run "update_alb_listener_name" {
  command = apply

  # ModifyListenerAttributes: listener_name, idle_timeout and request_timeout
  # are changed in place (the port and the protocol are untouched, so the
  # listener must not be recreated).
  variables {
    listener_name   = "alb-listener-tfagentflow-updated"
    idle_timeout    = 120
    request_timeout = 30
  }

  # The listener id is kept across the update: this proves the change went
  # through ModifyListenerAttributes and not through a destroy/create cycle.
  assert {
    condition     = tencentcloud_alb_listener.example.listener_id == run.apply_alb_listener.listener_id
    error_message = "an attribute update must keep the listener, expected ${run.apply_alb_listener.listener_id}, got: ${tencentcloud_alb_listener.example.listener_id}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.listener_name == "alb-listener-tfagentflow-updated"
    error_message = "listener_name should be renamed in place to alb-listener-tfagentflow-updated, got: ${tencentcloud_alb_listener.example.listener_name}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.idle_timeout == 120 && tencentcloud_alb_listener.example.request_timeout == 30
    error_message = "idle_timeout/request_timeout should be updated to 120/30, got: ${jsonencode([tencentcloud_alb_listener.example.idle_timeout, tencentcloud_alb_listener.example.request_timeout])}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.listener_port == var.listener_port && tencentcloud_alb_listener.example.listener_protocol == "HTTP"
    error_message = "listener_port/listener_protocol should be unchanged by the update, got: ${jsonencode([tencentcloud_alb_listener.example.listener_port, tencentcloud_alb_listener.example.listener_protocol])}"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.default_actions[0].target_group_config.target_groups[0].target_group_id == var.target_group_id
    error_message = "the listener should still forward to ${var.target_group_id} after the update"
  }
}

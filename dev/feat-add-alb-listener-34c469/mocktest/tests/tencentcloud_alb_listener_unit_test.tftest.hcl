# Mock (override) values for the listener under test. Provider Create/Read are
# not executed under override; the mocked values only have to be plausible and
# to satisfy the schema types of the resource version.
override_resource {
  target = tencentcloud_alb_listener.minimal
  values = {
    id                  = "lst-MockM001"
    listener_name       = "tf-mock-minimal"
    ca_enabled          = false
    ca_certificate_ids  = []
    certificate_ids     = []
    security_policy_id  = "tls-AbCd1234"
    http2_enabled       = false
    gzip_enabled        = true
    idle_timeout        = 15
    request_timeout     = 60
    x_forwarded_for_config = {
      x_forwarded_for_alb_id_enabled          = false
      x_forwarded_for_client_src_port_enabled = false
      x_forwarded_for_host_enabled            = false
      x_forwarded_for_mode                    = "append"
      x_forwarded_for_port_enabled            = false
      x_forwarded_for_proto_enabled           = false
      x_tencent_client_idn_enabled            = false
      x_tencent_client_sdn_enabled            = false
      x_tencent_client_serial_enabled         = false
      x_tencent_client_verify_enabled         = false
    }
  }
}

override_resource {
  target = tencentcloud_alb_listener.full
  values = {
    id                 = "lst-MockF002"
    ca_certificate_ids = []
  }
}

# Schema-level run: only the Required arguments are set, every Optional
# argument is omitted. A successful plan proves the schema accepts the
# configuration and that no Optional argument is accidentally Required.
run "plan_minimal_listener" {
  command = plan

  assert {
    condition     = tencentcloud_alb_listener.minimal.load_balancer_id == "alb-AbCd1234" && tencentcloud_alb_listener.minimal.listener_port == 80
    error_message = "load_balancer_id / listener_port should keep the configured values in the plan"
  }

  assert {
    condition     = tencentcloud_alb_listener.minimal.listener_protocol == "HTTP"
    error_message = "listener_protocol should keep the configured HTTP value in the plan"
  }

  assert {
    condition     = tencentcloud_alb_listener.minimal.default_actions[0].type == "TargetGroup" && tencentcloud_alb_listener.minimal.default_actions[0].target_group_config.target_groups[0].target_group_id == "lbtg-AbCd1234"
    error_message = "default_actions[0] should keep the configured TargetGroup action in the plan"
  }
}

# Schema-level run: every Optional argument of the resource version is set once
# so a typo in a nested attribute name / a type mismatch surfaces at plan time.
run "plan_full_listener" {
  command = plan

  assert {
    condition     = tencentcloud_alb_listener.full.listener_name == "tf-mock-alb-listener" && tencentcloud_alb_listener.full.security_policy_id == "tls-AbCd1234"
    error_message = "listener_name / security_policy_id should keep the configured values in the plan"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.idle_timeout == 15 && tencentcloud_alb_listener.full.request_timeout == 60
    error_message = "idle_timeout / request_timeout should keep the configured values in the plan"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.default_actions[0].target_group_config.target_group_sticky_session.enabled == true && tencentcloud_alb_listener.full.default_actions[0].target_group_config.target_group_sticky_session.timeout == 1000
    error_message = "target_group_sticky_session should keep the configured enabled/timeout values in the plan"
  }

  assert {
    condition     = length(tencentcloud_alb_listener.full.default_actions[0].target_group_config.target_groups) == 1 && tencentcloud_alb_listener.full.default_actions[0].target_group_config.target_groups[0].weight == 10
    error_message = "target_groups should keep the single configured target group with weight 10"
  }
}

# Apply + override: proves the configuration reaches an apply without the
# provider rejecting it and that outputs / references resolve.
run "apply_minimal_listener" {
  command = apply

  assert {
    condition     = tencentcloud_alb_listener.minimal.id == "lst-MockM001"
    error_message = "id should be the mocked listener id"
  }

  assert {
    condition     = output.minimal_id == tencentcloud_alb_listener.minimal.id && output.minimal_target_group_id == "lbtg-AbCd1234"
    error_message = "outputs should resolve to the listener id and the configured target group id"
  }
}

run "apply_full_listener" {
  command = apply

  assert {
    condition     = tencentcloud_alb_listener.full.id == "lst-MockF002"
    error_message = "id should be the mocked listener id"
  }

  assert {
    condition     = output.full_id == "lst-MockF002" && output.full_target_group_id == "lbtg-EfGh5678"
    error_message = "outputs should resolve to the mocked id and the configured target group id"
  }

  assert {
    condition     = tencentcloud_alb_listener.full.x_forwarded_for_config.x_forwarded_for_mode == "append"
    error_message = "x_forwarded_for_config.x_forwarded_for_mode should keep the configured append value"
  }
}

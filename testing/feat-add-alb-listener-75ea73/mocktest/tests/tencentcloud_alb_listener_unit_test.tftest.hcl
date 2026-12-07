override_resource {
  target = tencentcloud_alb_listener.example
  values = {
    id                = "alb-12345678#lst-12345678"
    listener_id       = "lst-12345678"
    load_balancer_id  = "alb-12345678"
    listener_port     = 80
    listener_protocol = "HTTP"
    listener_name     = "tf-test-alb-listener"
    default_actions = [
      {
        type = "ForwardGroup"
        target_group_config = {
          target_groups = [
            {
              target_group_id = "lbtg-abcdefgh"
              weight          = 10
            }
          ]
          target_group_sticky_session = null
        }
      }
    ]
  }
}

run "apply_alb_listener" {
  command = apply

  assert {
    condition     = tencentcloud_alb_listener.example.id == "alb-12345678#lst-12345678"
    error_message = "id should be the composite alb-12345678#lst-12345678"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.listener_id == "lst-12345678"
    error_message = "listener_id should be lst-12345678"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.load_balancer_id == "alb-12345678" && tencentcloud_alb_listener.example.listener_port == 80 && tencentcloud_alb_listener.example.listener_protocol == "HTTP"
    error_message = "load_balancer_id/listener_port/listener_protocol should keep the configured values"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.listener_name == "tf-test-alb-listener"
    error_message = "listener_name should be tf-test-alb-listener"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.default_actions[0].type == "ForwardGroup" && tencentcloud_alb_listener.example.default_actions[0].target_group_config.target_groups[0].target_group_id == "lbtg-abcdefgh"
    error_message = "default_actions[0] should forward to lbtg-abcdefgh with type ForwardGroup"
  }
}

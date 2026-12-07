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

run "import_alb_listener" {
  command = apply

  assert {
    condition     = tencentcloud_alb_listener.example.id == "alb-12345678#lst-12345678"
    error_message = "imported id should be alb-12345678#lst-12345678"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.load_balancer_id == "alb-12345678"
    error_message = "load_balancer_id should be parsed from the composite id"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.listener_id == "lst-12345678"
    error_message = "listener_id should be parsed from the composite id"
  }

  assert {
    condition     = tencentcloud_alb_listener.example.default_actions[0].target_group_config.target_groups[0].target_group_id == "lbtg-abcdefgh"
    error_message = "default_actions target group should be lbtg-abcdefgh"
  }
}

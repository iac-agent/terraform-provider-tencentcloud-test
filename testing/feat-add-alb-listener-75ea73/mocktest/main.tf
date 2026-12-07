provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource / data / action block(s) for the resource under test are appended
# below by the agent. Do not remove or modify the provider block above.
# ==============================================================================

# Create an HTTP listener on an ALB instance, forwarding to a single target
# group (the only default action type supported at creation time).
resource "tencentcloud_alb_listener" "example" {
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
      }
    }
  ]
}

import {
  to = tencentcloud_alb_listener.example
  id = "alb-12345678#lst-12345678"
}

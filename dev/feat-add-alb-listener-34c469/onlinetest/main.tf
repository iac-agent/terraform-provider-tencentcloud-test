provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource block(s) for the resource under test are appended below by the
# agent. Do not remove or modify the provider block above.
# ==============================================================================

# tencentcloud_alb_listener (ALB v20251030: CreateListener / DescribeListenerDetail
# / ModifyListenerAttributes / DeleteListener).
#
# Only the listener itself is managed here: the load balancer and the target
# group are referenced by id and are never created, modified or destroyed by
# this test. `terraform test` destroys the listener when the last run block
# finishes, so no residue is left behind and no existing resource is touched.
resource "tencentcloud_alb_listener" "example" {
  load_balancer_id  = var.load_balancer_id
  listener_port     = var.listener_port
  listener_protocol = "HTTP"
  listener_name     = var.listener_name

  # Both are mutable in place (ModifyListenerAttributes), the second run block
  # overrides idle_timeout to exercise the Update path.
  idle_timeout    = var.idle_timeout
  request_timeout = 60

  gzip_enabled = true

  default_actions = [
    {
      type = "TargetGroup"

      target_group_config = {
        target_groups = [
          {
            target_group_id = var.target_group_id
            weight          = 10
          }
        ]

        target_group_sticky_session = {
          enabled = true
          timeout = 1000
        }
      }
    }
  ]

  x_forwarded_for_config = {
    x_forwarded_for_mode = "append"
  }

  tags = [
    {
      tag_key   = "createdBy"
      tag_value = "tf-agentflow"
    }
  ]
}

output "listener_id" {
  description = "Listener id (lst-xxxxxxxx) returned by the real CreateListener."
  value       = tencentcloud_alb_listener.example.id
}

output "listener_name" {
  description = "Listener name read back from the real DescribeListenerDetail."
  value       = tencentcloud_alb_listener.example.listener_name
}

output "listener_default_target_group_id" {
  description = "Target group the listener default action forwards to."
  value       = tencentcloud_alb_listener.example.default_actions[0].target_group_config.target_groups[0].target_group_id
}

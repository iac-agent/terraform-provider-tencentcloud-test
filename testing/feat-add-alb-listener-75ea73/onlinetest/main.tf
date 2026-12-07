provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Fixed `-tfagentflow` suffix so the listener name can never collide with an
  # object created outside this test.
  listener_name = coalesce(var.listener_name, "alb-listener-tfagentflow")
}

# The provider does not manage new-generation ALB instances or target groups
# yet, so the parent load balancer and the forwarding target group are injected
# as variables. Only the listener below is created here and it is destroyed by
# `terraform test` at the end of the run, leaving no residue in the account.
#
# DeleteListener needs nothing but the listener id, so a listener never blocks
# the destruction of the test configuration.
resource "tencentcloud_alb_listener" "example" {
  load_balancer_id  = var.load_balancer_id
  listener_port     = var.listener_port
  listener_protocol = "HTTP"
  listener_name     = local.listener_name

  # Optional create arguments; idle_timeout / request_timeout are variables so
  # the update run below can change them in place, and their defaults stay away
  # from the API defaults (15 / 60) so the read-back assertions are meaningful.
  gzip_enabled    = true
  idle_timeout    = var.idle_timeout
  request_timeout = var.request_timeout

  # A listener supports exactly one default action, and at creation time the
  # only supported type is forwarding to a single target group.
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
      }
    }
  ]

  tags = [
    {
      tag_key   = "createdBy"
      tag_value = "tf-agentflow"
    }
  ]
}

# Exposed so a later run can prove that an attribute update keeps the same
# listener (in-place update instead of a recreation).
output "listener_id" {
  description = "Listener id of the listener created by this configuration."
  value       = tencentcloud_alb_listener.example.listener_id
}

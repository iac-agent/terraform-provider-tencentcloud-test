provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# The new-generation ALB product (alb v20251030) only exposes the listener
# resource in this provider build: neither the parent load balancer nor the
# forwarding target group is manageable here, so both ids are injected as
# dependency variables (`load_balancer_id`, `target_group_id`). Only the two
# listeners below are created (and destroyed by `terraform test` at the end of
# the run), leaving no residue on the cloud.

# Listener 1 (minimal): only the required arguments plus a name. Every
# optional attribute is omitted so the create run proves the optional
# attributes default cleanly on the cloud side (weight falls back to the
# cloud default of 10).
resource "tencentcloud_alb_listener" "minimal" {
  load_balancer_id  = var.load_balancer_id
  listener_port     = var.listener_port
  listener_protocol = "HTTP"
  listener_name     = var.listener_name

  default_actions = [
    {
      type = "TargetGroup"
      target_group_config = {
        target_groups = [
          {
            target_group_id = var.target_group_id
          }
        ]
      }
    },
  ]

  lifecycle {
    precondition {
      condition     = var.load_balancer_id != ""
      error_message = "load_balancer_id must be filled in the dependency form: the listener must attach to an existing new-generation ALB instance (alb-xxxxxxxx) in the same VPC as target_group_id."
    }

    precondition {
      condition     = var.target_group_id != ""
      error_message = "target_group_id must be filled in the dependency form: the default forwarding action targets an existing ALB target group (lbtg-xxxxxxxx) in the same VPC as the load balancer."
    }
  }
}

# Listener 2 (full): exercises the optional attributes covered by
# ModifyListenerAttributes (gzip, timeouts, weight, x_forwarded_for_config
# and tags). The update run of the test file renames it and changes
# request_timeout in place. Deletion protection does not exist on listeners,
# so both listeners are fully destroyable.
resource "tencentcloud_alb_listener" "full" {
  load_balancer_id  = var.load_balancer_id
  listener_port     = var.listener_port_full
  listener_protocol = "HTTP"
  listener_name     = var.listener_name_full
  gzip_enabled      = false
  idle_timeout      = 60
  request_timeout   = var.request_timeout

  default_actions = [
    {
      type = "TargetGroup"
      target_group_config = {
        target_groups = [
          {
            target_group_id = var.target_group_id
            weight          = 20
          }
        ]
      }
    },
  ]

  x_forwarded_for_config = {
    x_forwarded_for_mode         = "append"
    x_forwarded_for_host_enabled = true
  }

  tags = [
    {
      tag_key   = "createdBy"
      tag_value = "tf-agentflow"
    },
  ]

  lifecycle {
    precondition {
      condition     = var.load_balancer_id != ""
      error_message = "load_balancer_id must be filled in the dependency form: the listener must attach to an existing new-generation ALB instance (alb-xxxxxxxx) in the same VPC as target_group_id."
    }

    precondition {
      condition     = var.target_group_id != ""
      error_message = "target_group_id must be filled in the dependency form: the default forwarding action targets an existing ALB target group (lbtg-xxxxxxxx) in the same VPC as the load balancer."
    }
  }
}

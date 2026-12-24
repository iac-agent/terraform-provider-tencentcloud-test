provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# The new-generation ALB product (alb v20251030) exposes the forwarding rule
# resource in this provider build only: neither the parent load balancer nor
# the L7 listener is manageable here, so both ids are injected as dependency
# variables (`load_balancer_id`, `listener_id`). Only the single rule below is
# created (and destroyed by `terraform test` at the end of the run), leaving
# no residue on the cloud.
#
# The action list uses a Redirect action so the case needs no target group
# (lbtg-xxxxxxxx) dependency: redirection is the cheapest valid terminal
# action that creates no extra cloud resources.
resource "tencentcloud_alb_rule" "this" {
  load_balancer_id = var.load_balancer_id
  listener_id      = var.listener_id
  priority         = var.priority
  rule_name        = var.rule_name

  # `direction` is intentionally omitted: it is Optional+Computed and the cloud
  # default (Request) is asserted in the create run.

  conditions = [{
    type        = "Path"
    path_config = [var.rule_path]
  }]

  actions = [{
    order = 1
    type  = "Redirect"
    redirect_config = {
      http_code = 301
      path      = "/redirected"
    }
  }]

  tags = [{
    tag_key   = "usage"
    tag_value = "agentflow-online-test"
  }]

  lifecycle {
    precondition {
      condition     = var.load_balancer_id != ""
      error_message = "load_balancer_id must be filled in the dependency form: the forwarding rule must attach to an existing L7 listener of an existing new-generation ALB instance (alb-xxxxxxxx)."
    }

    precondition {
      condition     = var.listener_id != ""
      error_message = "listener_id must be filled in the dependency form: the forwarding rule must attach to an existing L7 listener (lst-xxxxxxxx) of the dependency load balancer."
    }
  }
}

output "rule_id" {
  description = "Id of the created forwarding rule, captured by the create run and compared in the update run to prove the update is in-place (no replacement)."
  value       = tencentcloud_alb_rule.this.id
}

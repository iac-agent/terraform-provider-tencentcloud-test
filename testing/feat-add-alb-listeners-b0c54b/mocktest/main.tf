provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource / data / action block(s) for the resource under test are appended
# below by the agent. Do not remove or modify the provider block above.
# ==============================================================================

# tencentcloud_alb_listeners is the read-only data source for DescribeListeners
# (ALB v2025-10-30): load_balancer_id is required, listener_ids / filters are
# optional query filters, listeners is the computed result list.

# Filters + listener_ids are both configured, so the optional query-input
# mapping is exercised on top of the required load_balancer_id.
data "tencentcloud_alb_listeners" "filtered" {
  load_balancer_id = "alb-f8q2xk9m"
  listener_ids     = ["lst-d9p3k7wa"]

  filters = [
    {
      name   = "Protocol"
      values = ["HTTP"]
    }
  ]
}

# Minimal form: only the required argument, every optional input omitted.
data "tencentcloud_alb_listeners" "minimal" {
  load_balancer_id = "alb-e5f6g7h8"
}

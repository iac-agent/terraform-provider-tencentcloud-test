provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# tencentcloud_alb_listeners is a READ-ONLY data source for DescribeListeners
# (ALB v2025-10-30). This configuration creates nothing, so `terraform test`
# has nothing to destroy and cannot leave any residue in the account.
#
# The parent ALB instance (and its existing listeners) cannot be managed by this
# provider yet, so the ALB id is injected as a variable; only the *query* is
# exercised here — the instance itself is never created, modified or deleted.
# ==============================================================================

# 1) Required argument only: load_balancer_id. Every optional query input is
#    omitted, so the whole listener set of the instance is returned.
data "tencentcloud_alb_listeners" "basic" {
  load_balancer_id = var.load_balancer_id
}

# 2) Protocol filter: a real server-side filter (the flattening of the returned
#    listeners is the same, only the result set is narrowed).
data "tencentcloud_alb_listeners" "filtered_by_protocol" {
  load_balancer_id = var.load_balancer_id

  filters = [
    {
      name   = "Protocol"
      values = [var.listener_protocol]
    }
  ]
}

# 3) listener_ids query input: exact-id lookup. The queried id is taken from the
#    unfiltered read above — i.e. from the real cloud response of
#    DescribeListeners — so the instance must already have at least one
#    listener. No pre-existing resource is referenced or modified; the data
#    source is read-only.
data "tencentcloud_alb_listeners" "by_listener_id" {
  load_balancer_id = var.load_balancer_id
  listener_ids     = [data.tencentcloud_alb_listeners.basic.listeners[0].listener_id]
}

output "listener_count" {
  description = "Number of listeners returned by the unfiltered read of DescribeListeners."
  value       = length(data.tencentcloud_alb_listeners.basic.listeners)
}

output "listener_ids" {
  description = "Listener ids returned by the unfiltered read of DescribeListeners."
  value       = [for l in data.tencentcloud_alb_listeners.basic.listeners : l.listener_id]
}

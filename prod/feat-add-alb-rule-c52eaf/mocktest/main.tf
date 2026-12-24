provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Minimal rule: only the required arguments (load_balancer_id, listener_id,
# conditions, actions, priority). Every optional attribute is omitted so
# plan-time schema validation proves the optional attributes default cleanly
# (Optional+Computed: direction / rule_name / tags).
resource "tencentcloud_alb_rule" "minimal" {
  load_balancer_id = "alb-12345678"
  listener_id      = "lst-11111111"
  priority         = 10

  conditions = [{
    type        = "Path"
    path_config = ["/api"]
  }]

  actions = [{
    order = 1
    type  = "TargetGroup"
    target_group_config = {
      target_groups = [{
        target_group_id = "lbtg-12345678"
      }]
    }
  }]
}

# Full rule: exercises every optional attribute accepted by the schema
# (direction, rule_name, all condition config variants, insert_header action,
# target group weights + sticky session, tags and the timeouts block).
resource "tencentcloud_alb_rule" "full" {
  load_balancer_id = "alb-87654321"
  listener_id      = "lst-22222222"
  priority         = 20
  direction        = "Request"
  rule_name        = "tf-rule-mocktest"

  conditions = [
    {
      type        = "Host"
      host_config = ["www.mock-test.com"]
    },
    {
      type        = "Path"
      path_config = ["/app"]
    },
    {
      type          = "Method"
      method_config = ["GET", "POST"]
    },
    {
      type = "Header"
      header_config = {
        key    = "X-Mock-Header"
        values = ["foo", "bar"]
      }
    },
    {
      type = "QueryString"
      query_string_config = [{
        key   = "lang"
        value = "en"
      }]
    },
    {
      type            = "SourceIp"
      source_ip_config = ["10.0.0.0/8"]
    },
    {
      type = "Cookie"
      cookie_config = [{
        key   = "session"
        value = "abc123"
      }]
    },
  ]

  actions = [
    {
      order = 1
      type  = "InsertHeader"
      insert_header_config = {
        key        = "X-Injected-Header"
        value      = "ClientIp"
        value_type = "SystemDefined"
      }
    },
    {
      order = 2
      type  = "TargetGroup"
      target_group_config = {
        target_groups = [{
          target_group_id = "lbtg-87654321"
          weight          = 30
        }]
        target_group_sticky_session = {
          enabled = true
          timeout = 300
        }
      }
    },
  ]

  tags = [{
    tag_key   = "env"
    tag_value = "mocktest"
  }]

  timeouts {
    create = "20m"
    update = "20m"
    delete = "20m"
  }
}

output "rule_forward_target" {
  description = "Checks reference resolution into nested action target group values."
  value       = tolist(tolist(tencentcloud_alb_rule.minimal.actions)[0].target_group_config.target_groups)[0].target_group_id
}

output "full_insert_header_value_type" {
  description = "Extracts the InsertHeader action's value_type from the full rule."
  value       = [for a in tencentcloud_alb_rule.full.actions : a if a.type == "InsertHeader"][0].insert_header_config.value_type
}

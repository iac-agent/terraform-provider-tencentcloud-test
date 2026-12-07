provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource / data / action block(s) for the resource under test are appended
# below by the agent. Do not remove or modify the provider block above.
# ==============================================================================

locals {
  alb_id = "alb-AbCd1234"
}

# Minimal listener: only the arguments the resource version marks as Required
# (load_balancer_id / listener_port / listener_protocol / default_actions).
# Every Optional(+Computed) argument is omitted on purpose so the plan phase
# proves the schema accepts a configuration that relies on defaults.
resource "tencentcloud_alb_listener" "minimal" {
  load_balancer_id  = local.alb_id
  listener_port     = 80
  listener_protocol = "HTTP"

  default_actions = [
    {
      type = "TargetGroup"

      target_group_config = {
        target_groups = [
          {
            target_group_id = "lbtg-AbCd1234"
          }
        ]
      }
    }
  ]
}

# Full listener: every Optional argument of the resource version is set once,
# including the nested target group / sticky session / x-forwarded-for blocks.
resource "tencentcloud_alb_listener" "full" {
  load_balancer_id   = "alb-EfGh5678"
  listener_port      = 443
  listener_protocol  = "HTTPS"
  listener_name      = "tf-mock-alb-listener"
  ca_enabled         = false
  certificate_ids    = ["cert-AbCd1234"]
  security_policy_id = "tls-AbCd1234"
  http2_enabled      = true
  gzip_enabled       = true
  idle_timeout       = 15
  request_timeout    = 60
  client_token       = "tf-mock-client-token"

  x_forwarded_for_config = {
    x_forwarded_for_mode         = "append"
    x_forwarded_for_port_enabled = true
  }

  default_actions = [
    {
      type = "TargetGroup"

      target_group_config = {
        target_groups = [
          {
            target_group_id = "lbtg-EfGh5678"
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

  tags = [
    {
      tag_key   = "env"
      tag_value = "mocktest"
    }
  ]
}

output "minimal_id" {
  description = "Listener id of the minimal listener (mock value under override)."
  value       = tencentcloud_alb_listener.minimal.id
}

output "minimal_target_group_id" {
  description = "Target group referenced by the minimal listener default action."
  value       = tencentcloud_alb_listener.minimal.default_actions[0].target_group_config.target_groups[0].target_group_id
}

output "full_id" {
  description = "Listener id of the full listener (mock value under override)."
  value       = tencentcloud_alb_listener.full.id
}

output "full_target_group_id" {
  description = "Target group referenced by the full listener default action."
  value       = tencentcloud_alb_listener.full.default_actions[0].target_group_config.target_groups[0].target_group_id
}

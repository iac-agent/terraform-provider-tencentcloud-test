provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Minimal target group: only the required arguments (target_type, vpc_id).
# health_check_config is given its minimal valid form: the provider validator
# requires the block to be set explicitly, because an omitted block leaves the
# cloud default in charge (health checks enabled with no health check host),
# which the ALB API rejects asynchronously after the target group is created.
resource "tencentcloud_alb_target_group" "minimal" {
  target_type = "Instance"
  vpc_id      = "vpc-mock1234"

  health_check_config = {
    health_check_enabled = false
  }
}

# Full target group: exercises every optional attribute accepted by the
# schema (protocol, target_group_name, scheduler_algorithm, keepalive_enabled,
# nested health_check_config / sticky_session_config, tags and timeouts).
resource "tencentcloud_alb_target_group" "full" {
  target_type         = "Instance"
  vpc_id              = "vpc-mock5678"
  protocol            = "HTTP"
  target_group_name   = "tf-tg-mocktest"
  scheduler_algorithm = "wlc"
  keepalive_enabled   = true

  health_check_config = {
    health_check_enabled            = true
    health_check_protocol            = "HTTP"
    health_check_host                = "health.example.com"
    health_check_path                = "/healthz"
    health_check_method              = "GET"
    health_check_codes               = ["http_2xx", "http_3xx"]
    health_check_http_version        = "HTTP1.1"
    health_check_port                = 8080
    health_check_interval            = 10
    health_check_timeout             = 5
    health_check_healthy_threshold   = 3
    health_check_unhealthy_threshold = 3
  }

  sticky_session_config = {
    sticky_session_enabled = true
    sticky_session_type    = "Insert"
    cookie                 = "tf-mock-cookie"
    cookie_timeout         = 2000
  }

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

output "target_group_id" {
  description = "Checks that the resource id resolves from state."
  value       = tencentcloud_alb_target_group.minimal.id
}

output "target_group_health_host" {
  description = "Checks reference resolution into the nested health check config."
  value       = tencentcloud_alb_target_group.full.health_check_config.health_check_host
}

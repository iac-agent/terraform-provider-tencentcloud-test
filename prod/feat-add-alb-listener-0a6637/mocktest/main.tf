provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Minimal listener: only the required arguments (load_balancer_id,
# listener_port, listener_protocol, default_actions). Every optional
# attribute is omitted so plan-time schema validation proves the optional
# attributes default cleanly (Optional+Computed).
resource "tencentcloud_alb_listener" "minimal" {
  load_balancer_id  = "alb-12345678"
  listener_port     = 80
  listener_protocol = "HTTP"

  default_actions = [{
    type = "TargetGroup"
    target_group_config = {
      target_groups = [{
        target_group_id = "lbtg-12345678"
      }]
    }
  }]
}

# Full listener: exercises every optional attribute accepted by the schema.
resource "tencentcloud_alb_listener" "full" {
  load_balancer_id   = "alb-87654321"
  listener_port      = 443
  listener_protocol  = "HTTPS"
  listener_name      = "tf-listener-mocktest"
  gzip_enabled       = false
  http2_enabled      = true
  idle_timeout       = 60
  request_timeout    = 120
  security_policy_id = "tls-12345678"
  certificate_ids    = ["cert-12345678"]
  ca_enabled         = true
  ca_certificate_ids = ["cert-ca12345"]

  default_actions = [{
    type = "TargetGroup"
    target_group_config = {
      target_groups = [{
        target_group_id = "lbtg-87654321"
        weight          = 20
      }]
      target_group_sticky_session = {
        enabled = true
        timeout = 200
      }
    }
  }]

  x_forwarded_for_config = {
    x_forwarded_for_mode             = "append"
    x_forwarded_for_port_enabled     = true
    x_forwarded_for_proto_enabled    = true
    x_forwarded_for_host_enabled     = true
    x_tencent_client_sdn_enabled     = true
    x_tencent_client_verify_enabled  = true
    x_forwarded_for_client_src_port_enabled = true
    x_forwarded_for_alb_id_enabled   = true
    x_tencent_client_serial_enabled  = false
    x_tencent_client_idn_enabled     = false
  }

  tags = [{
    tag_key   = "env"
    tag_value = "mocktest"
  }]
}

output "listener_forward_target" {
  description = "Checks reference resolution into nested default action values."
  value       = tencentcloud_alb_listener.minimal.default_actions[0].target_group_config.target_groups[0].target_group_id
}

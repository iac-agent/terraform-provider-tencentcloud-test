provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource / data / action block(s) for the resource under test are appended
# below by the agent. Do not remove or modify the provider block above.
# ==============================================================================

# Fully specified HTTP health check template: every argument the
# CreateHealthCheckTemplate / DescribeHealthCheckTemplates pair covers is set
# explicitly, including tags.
resource "tencentcloud_alb_health_check_template" "http" {
  health_check_template_name       = "tf-test-hct-http"
  health_check_protocol            = "HTTP"
  health_check_http_version        = "HTTP1.1"
  health_check_method              = "HEAD"
  health_check_path                = "/"
  health_check_host                = "example.com"
  health_check_port                = 8080
  health_check_codes               = ["http_2xx"]
  health_check_interval            = 5
  health_check_timeout             = 2
  health_check_healthy_threshold   = 2
  health_check_unhealthy_threshold = 2

  tags = [
    {
      tag_key   = "tf-test-key"
      tag_value = "tf-test-value"
    }
  ]
}

# Minimal template: only the name is configured, so every other argument is
# Optional+Computed and must be adopted from the cloud-side read-back.
resource "tencentcloud_alb_health_check_template" "minimal" {
  health_check_template_name = "tf-test-hct-minimal"
}

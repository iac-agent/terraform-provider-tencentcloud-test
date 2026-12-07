# Unit (mock) tests for tencentcloud_alb_health_check_template.
#
# override_resource replaces the values Terraform persists after apply, so no
# real cloud API is called. The create API (CreateHealthCheckTemplate) returns
# the template id (`hct-` prefix), which becomes the state id; every other
# configurable argument is Optional+Computed and is filled from the
# DescribeHealthCheckTemplates read-back that follows.

override_resource {
  target = tencentcloud_alb_health_check_template.http
  values = {
    id                               = "hct-4f1d2c9a"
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
}

override_resource {
  target = tencentcloud_alb_health_check_template.minimal
  values = {
    id                               = "hct-8a7b6c5d"
    health_check_template_name       = "tf-test-hct-minimal"
    health_check_protocol            = "HTTP"
    health_check_http_version        = "HTTP1.1"
    health_check_method              = "HEAD"
    health_check_path                = "/"
    health_check_host                = "example.com"
    health_check_port                = 0
    health_check_codes               = ["http_2xx"]
    health_check_interval            = 5
    health_check_timeout             = 2
    health_check_healthy_threshold   = 2
    health_check_unhealthy_threshold = 2
  }
}

run "create_http_health_check_template" {
  command = apply

  assert {
    condition     = tencentcloud_alb_health_check_template.http.id == "hct-4f1d2c9a"
    error_message = "id should be the hct- prefixed template id returned by CreateHealthCheckTemplate"
  }

  assert {
    condition     = can(regex("^hct-[0-9a-z]+$", tencentcloud_alb_health_check_template.http.id))
    error_message = "the template id should follow the hct-<alphanumeric> format used by every health check template API"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.http.health_check_template_name == "tf-test-hct-http" && tencentcloud_alb_health_check_template.http.health_check_protocol == "HTTP" && tencentcloud_alb_health_check_template.http.health_check_http_version == "HTTP1.1" && tencentcloud_alb_health_check_template.http.health_check_method == "HEAD"
    error_message = "name/protocol/http_version/method should keep the configured values"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.http.health_check_path == "/" && tencentcloud_alb_health_check_template.http.health_check_host == "example.com" && tencentcloud_alb_health_check_template.http.health_check_port == 8080 && tencentcloud_alb_health_check_template.http.health_check_codes == toset(["http_2xx"])
    error_message = "path/host/port/codes should keep the configured values"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.http.health_check_interval == 5 && tencentcloud_alb_health_check_template.http.health_check_timeout == 2 && tencentcloud_alb_health_check_template.http.health_check_healthy_threshold == 2 && tencentcloud_alb_health_check_template.http.health_check_unhealthy_threshold == 2
    error_message = "interval/timeout/healthy/unhealthy thresholds should keep the configured values"
  }

  assert {
    condition     = length(tencentcloud_alb_health_check_template.http.tags) == 1 && contains([for t in tencentcloud_alb_health_check_template.http.tags : "${t.tag_key}=${t.tag_value}"], "tf-test-key=tf-test-value")
    error_message = "tags should keep the configured tf-test-key/tf-test-value pair"
  }
}

run "create_minimal_health_check_template_adopts_defaults" {
  command = apply

  assert {
    condition     = tencentcloud_alb_health_check_template.minimal.id == "hct-8a7b6c5d"
    error_message = "id should be the template id returned by CreateHealthCheckTemplate"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.minimal.health_check_template_name == "tf-test-hct-minimal"
    error_message = "health_check_template_name should keep the configured value"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.minimal.health_check_protocol == "HTTP" && tencentcloud_alb_health_check_template.minimal.health_check_method == "HEAD"
    error_message = "an omitted protocol/method should adopt the cloud-side defaults HTTP/HEAD"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.minimal.health_check_interval == 5 && tencentcloud_alb_health_check_template.minimal.health_check_timeout == 2
    error_message = "an omitted interval/timeout should adopt the cloud-side defaults 5/2"
  }

  assert {
    condition     = tencentcloud_alb_health_check_template.minimal.health_check_healthy_threshold == 2 && tencentcloud_alb_health_check_template.minimal.health_check_unhealthy_threshold == 2 && tencentcloud_alb_health_check_template.minimal.health_check_port == 0 && tencentcloud_alb_health_check_template.minimal.health_check_codes == toset(["http_2xx"])
    error_message = "an omitted thresholds/port/codes should adopt the cloud-side defaults 2/2/0/http_2xx"
  }
}

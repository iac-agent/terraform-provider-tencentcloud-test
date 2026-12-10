provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full security policy: exercises the newly added precise_match_rules (with a
# Redirect action and redirect_action_parameters.url) and
# rate_limiting_rules.rules (with mode / count_by / action) under
# security_policy.custom_rules. Mock tests never call the real cloud API.
resource "tencentcloud_teo_security_policy_config" "full" {
  zone_id = "zone-mock0001"
  entity  = "ZoneDefaultPolicy"

  security_policy {
    custom_rules {
      precise_match_rules {
        name      = "tf-mock-precise-rule"
        condition = "http.request.uri.path contains \"/login\""
        action {
          name = "Redirect"
          redirect_action_parameters {
            url = "https://example.com/blocked.html"
          }
        }
        enabled  = "on"
        priority = 10
      }
    }

    rate_limiting_rules {
      rules {
        name                  = "tf-mock-rate-limit-rule"
        condition             = "http.request.uri.path contains \"/api/\""
        mode                  = "Block"
        count_by              = ["http.request.ip"]
        max_request_threshold = 100
        counting_period       = "1m"
        action_duration       = "5m"
        action {
          name = "Monitor"
        }
        priority = 20
        enabled  = "on"
      }
    }
  }
}

# Minimal zone-default policy: only the required arguments, all optional
# nested blocks omitted.
resource "tencentcloud_teo_security_policy_config" "minimal" {
  zone_id = "zone-mock0002"
  entity  = "ZoneDefaultPolicy"
}

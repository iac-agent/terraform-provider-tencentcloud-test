provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  mock_domain = "example.mock.com"
}

# Full configuration: all authoritative fields, including nested job_date_time
resource "tencentcloud_waf_custom_rule" "full" {
  name        = "tf-mock-full-rule"
  sort_id     = "5"
  expire_time = "1893427200"
  domain      = local.mock_domain
  action_type = "1"
  redirect    = "https://example.mock.com/blocked"
  status      = "1"

  strategies {
    field              = "IP"
    compare_func       = "ipmatch"
    content            = "1.2.3.4,5.6.7.8"
    arg                = ""
    case_not_sensitive = 0
  }

  strategies {
    field              = "URL"
    compare_func       = "contains"
    content            = "/mock-path"
    arg                = ""
    case_not_sensitive = 1
  }

  job_type = "TimedJob"

  job_date_time {
    timed {
      start_date_time = 1750000000
      end_date_time   = 1790000000
    }

    time_t_zone = "UTC+8"
  }
}

# Minimal configuration: only required fields, all optional fields omitted
resource "tencentcloud_waf_custom_rule" "minimal" {
  name        = "tf-mock-minimal-rule"
  sort_id     = "10"
  expire_time = "0"
  domain      = local.mock_domain
  action_type = "3"

  strategies {
    field        = "METHOD"
    compare_func = "eq"
    content      = "POST"
    arg          = ""
  }
}

# Closed rule: status = "0" exercises the ModifyCustomRuleStatus branch
resource "tencentcloud_waf_custom_rule" "closed" {
  name        = "tf-mock-closed-rule"
  sort_id     = "20"
  expire_time = "1893427200"
  domain      = local.mock_domain
  action_type = "1"
  status      = "0"

  strategies {
    field        = "IP"
    compare_func = "ipnmatch"
    content      = "9.9.9.9"
    arg          = ""
  }
}

# Computed attribute read-back through a data-style reference
output "full_rule_id" {
  value = tencentcloud_waf_custom_rule.full.rule_id
}

output "closed_rule_id" {
  value = tencentcloud_waf_custom_rule.closed.rule_id
}

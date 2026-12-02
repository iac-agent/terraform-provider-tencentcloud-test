run "create_inference_domain_online" {
  command = apply

  # id format: zoneId#serviceId#domain
  assert {
    condition     = tencentcloud_teo_inference_domain.example-tfagentflow.id == "${var.zone_id}#${var.service_id}#${var.domain}"
    error_message = "resource id should be zoneId#serviceId#domain after real cloud creation"
  }

  assert {
    condition     = tencentcloud_teo_inference_domain.example-tfagentflow.zone_id == var.zone_id
    error_message = "zone_id should echo the configured zone id from the real DescribeInferenceDomains read"
  }

  assert {
    condition     = tencentcloud_teo_inference_domain.example-tfagentflow.service_id == var.service_id
    error_message = "service_id should echo the configured inference service id"
  }

  assert {
    condition     = tencentcloud_teo_inference_domain.example-tfagentflow.domain == var.domain
    error_message = "domain should echo the configured inference domain"
  }

  assert {
    condition     = contains(["On", "Off"], tencentcloud_teo_inference_domain.example-tfagentflow.auth_switch)
    error_message = "auth_switch should be the configured value (On or Off) after the real read"
  }

  # computed fields are refreshed from the real cloud API
  assert {
    condition     = tencentcloud_teo_inference_domain.example-tfagentflow.status != ""
    error_message = "status should be returned by real DescribeInferenceDomains (Online/Process/Offline/Init/Forbidden)"
  }

  assert {
    condition     = tencentcloud_teo_inference_domain.example-tfagentflow.cname != ""
    error_message = "cname should be assigned by the platform for a created inference domain"
  }

  assert {
    condition     = can(regex("^\\d{4}-\\d{2}-\\d{2}", tencentcloud_teo_inference_domain.example-tfagentflow.create_time))
    error_message = "create_time should look like an ISO timestamp returned by the real API"
  }
}

run "update_auth_switch_plan" {
  command = plan

  # No dedicated update API exists: the provider's Update callback re-issues
  # CreateInferenceDomain with the new AuthSwitch. This plan-only run verifies
  # the no-op path against the live state: identity fields are ForceNew and
  # must not be replaced, and computed fields keep their real-cloud values.
  assert {
    condition     = tencentcloud_teo_inference_domain.example-tfagentflow.id == "${var.zone_id}#${var.service_id}#${var.domain}"
    error_message = "resource id must remain zoneId#serviceId#domain across the update-path plan"
  }

  assert {
    condition     = tencentcloud_teo_inference_domain.example-tfagentflow.zone_id == var.zone_id && tencentcloud_teo_inference_domain.example-tfagentflow.service_id == var.service_id && tencentcloud_teo_inference_domain.example-tfagentflow.domain == var.domain
    error_message = "identity fields (all ForceNew) must stay unchanged between applies"
  }

  assert {
    condition     = tencentcloud_teo_inference_domain.example-tfagentflow.status != ""
    error_message = "status from the previous real-cloud apply must remain readable during plan"
  }
}

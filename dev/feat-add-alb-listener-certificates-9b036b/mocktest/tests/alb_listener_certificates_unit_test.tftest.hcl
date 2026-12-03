# Mock tests for the tencentcloud_alb_listener_certificates data source
# (DescribeListenerCertificates, ALB v2025-10-30).
#
# Terraform 1.11's override_data cannot build a list-of-object value for a
# framework ListNestedAttribute (it always yields a tuple and fails with
# "expected object type, found tuple"; function calls such as tolist() are
# also rejected in mock values), so certificates is not mocked explicitly and
# stays an empty list. The scalar query-input / id attributes are asserted
# directly; the element-level certificate mapping is covered by the provider's
# Go unit tests (data_source_tc_alb_listener_certificates_test.go).

override_data {
  target = data.tencentcloud_alb_listener_certificates.svr
  values = {
    id               = "mock-listener-certificates-svr"
    certificate_type = "SVR"
    listener_id      = "lst-d9p3k7wa"
    load_balancer_id = "alb-f8q2xk9m"
  }
}

override_data {
  target = data.tencentcloud_alb_listener_certificates.ca
  values = {
    id               = "mock-listener-certificates-ca"
    certificate_type = "CA"
    listener_id      = "lst-a1b2c3d4"
    load_balancer_id = "alb-e5f6g7h8"
  }
}

run "query_svr_certificates" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_listener_certificates.svr.id == "mock-listener-certificates-svr"
    error_message = "data source id should resolve to the mocked token"
  }

  assert {
    condition     = data.tencentcloud_alb_listener_certificates.svr.certificate_type == "SVR" && data.tencentcloud_alb_listener_certificates.svr.listener_id == "lst-d9p3k7wa" && data.tencentcloud_alb_listener_certificates.svr.load_balancer_id == "alb-f8q2xk9m"
    error_message = "certificate_type / listener_id / load_balancer_id should keep the configured query inputs"
  }

  assert {
    condition     = length(data.tencentcloud_alb_listener_certificates.svr.certificates) == 0
    error_message = "unmocked certificates should be an empty list in mock state"
  }
}

run "query_ca_certificates" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_listener_certificates.ca.id == "mock-listener-certificates-ca"
    error_message = "CA data source id should resolve to its own mocked token"
  }

  assert {
    condition     = data.tencentcloud_alb_listener_certificates.ca.certificate_type == "CA" && data.tencentcloud_alb_listener_certificates.ca.listener_id == "lst-a1b2c3d4" && data.tencentcloud_alb_listener_certificates.ca.load_balancer_id == "alb-e5f6g7h8"
    error_message = "CA instance should keep its own configured query inputs"
  }

  assert {
    condition     = length(data.tencentcloud_alb_listener_certificates.ca.certificates) == 0 && data.tencentcloud_alb_listener_certificates.ca.id != data.tencentcloud_alb_listener_certificates.svr.id
    error_message = "CA certificates should be an empty list and the two instances should have distinct ids"
  }
}

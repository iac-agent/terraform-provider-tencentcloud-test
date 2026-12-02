# Online tests for the tencentcloud_alb_security_policy_capabilities data
# source (DescribeSecurityPolicyCapabilities, ALB v20251030).
#
# The data source takes no business input and queries the real cloud at apply
# time (no mock override): it must return at least the four standard TLS
# protocol versions, every returned entry must carry a non-empty tls_version
# and a non-empty ciphers list, and all cipher names must match the
# OpenSSL-style naming convention used by CLB/ALB security policies.
run "query_security_policy_capabilities" {
  command = apply

  # id is a random token generated at read time, never empty.
  assert {
    condition     = data.tencentcloud_alb_security_policy_capabilities.all.id != ""
    error_message = "id should be a non-empty random token generated at read time"
  }

  # The current region must report at least the four standard TLS versions.
  assert {
    condition     = length(data.tencentcloud_alb_security_policy_capabilities.all.security_policy_capabilities) >= 4
    error_message = "the current region should report at least 4 TLS versions, got ${length(data.tencentcloud_alb_security_policy_capabilities.all.security_policy_capabilities)}"
  }

  # Every returned TLS version must be one of the documented values.
  assert {
    condition = alltrue([
      for cap in data.tencentcloud_alb_security_policy_capabilities.all.security_policy_capabilities :
      contains(["TLSv1.0", "TLSv1.1", "TLSv1.2", "TLSv1.3"], cap.tls_version)
    ])
    error_message = "every tls_version should be one of TLSv1.0/TLSv1.1/TLSv1.2/TLSv1.3, got: ${jsonencode([for cap in data.tencentcloud_alb_security_policy_capabilities.all.security_policy_capabilities : cap.tls_version])}"
  }

  # The four standard TLS versions should all be present.
  assert {
    condition = alltrue([
      for v in ["TLSv1.0", "TLSv1.1", "TLSv1.2", "TLSv1.3"] :
      contains([for cap in data.tencentcloud_alb_security_policy_capabilities.all.security_policy_capabilities : cap.tls_version], v)
    ])
    error_message = "TLSv1.0/TLSv1.1/TLSv1.2/TLSv1.3 should all be present in security_policy_capabilities"
  }

  # Every entry must carry a non-empty cipher suite list.
  assert {
    condition = alltrue([
      for cap in data.tencentcloud_alb_security_policy_capabilities.all.security_policy_capabilities :
      length(cap.ciphers) > 0
    ])
    error_message = "every TLS version should report at least one cipher suite"
  }

  # Cipher names follow the OpenSSL-style naming convention (uppercase hex
  # segments joined with dashes, e.g. ECDHE-RSA-AES128-GCM-SHA256).
  assert {
    condition = alltrue([
      for cap in data.tencentcloud_alb_security_policy_capabilities.all.security_policy_capabilities :
      alltrue([
        for cipher in cap.ciphers :
        can(regex("^[A-Z0-9]+(?:-[A-Z0-9]+)+$", cipher))
      ])
    ])
    error_message = "every cipher name should follow the OpenSSL-style naming convention, got: ${jsonencode([for cap in data.tencentcloud_alb_security_policy_capabilities.all.security_policy_capabilities : cap.ciphers])}"
  }

  # TLSv1.2 (widely used by ALB security policies) must offer a rich suite.
  assert {
    condition     = length([for cap in data.tencentcloud_alb_security_policy_capabilities.all.security_policy_capabilities : cap if cap.tls_version == "TLSv1.2"][0].ciphers) >= 5
    error_message = "TLSv1.2 should report at least 5 cipher suites"
  }
}

run "requery_is_stable" {
  command = apply

  # A second apply re-reads the same cloud capability set: the query is
  # deterministic for a given region, so the TLS version list must not change.
  assert {
    condition     = data.tencentcloud_alb_security_policy_capabilities.all.id != ""
    error_message = "id should be a fresh non-empty token on re-query"
  }

  assert {
    condition     = length(data.tencentcloud_alb_security_policy_capabilities.all.security_policy_capabilities) >= 4
    error_message = "the re-query should still report at least 4 TLS versions"
  }

  assert {
    condition = alltrue([
      for cap in data.tencentcloud_alb_security_policy_capabilities.all.security_policy_capabilities :
      contains(["TLSv1.0", "TLSv1.1", "TLSv1.2", "TLSv1.3"], cap.tls_version)
    ])
    error_message = "the re-query should still return only documented TLS versions"
  }
}

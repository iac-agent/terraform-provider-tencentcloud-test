# Online tests for the tencentcloud_alb_security_policy_capabilities data source
# (DescribeSecurityPolicyCapabilities, alb v2025-10-30).
#
# No override_data / mock values are used: each run block applies the data
# block against the real cloud API and asserts the actual
# DescribeSecurityPolicyCapabilities response. The API takes no request
# parameters and is a pure read, so nothing is created or destroyed in the
# account.

run "query_security_policy_capabilities" {
  command = apply

  # --- state id: provider-minted random token (resource_id = fwHelper.BuildToken()) ---
  assert {
    condition     = data.tencentcloud_alb_security_policy_capabilities.this.id != null && data.tencentcloud_alb_security_policy_capabilities.this.id != ""
    error_message = "data source id should be a non-empty provider-minted token, got: ${data.tencentcloud_alb_security_policy_capabilities.this.id}"
  }

  # --- the region must expose at least one TLS version capability ---
  assert {
    condition     = length(data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities) > 0
    error_message = "DescribeSecurityPolicyCapabilities should return at least one TLS version capability in the current region, got an empty list"
  }

  # --- every capability item exposes both attributes with valid values ---
  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities :
      can(item.tls_version) && can(item.ciphers)
    ])
    error_message = "every capability item should expose both tls_version and ciphers attributes"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities :
      item.tls_version != null && can(regex("^TLSv1\\.[0-3]$", item.tls_version))
    ])
    error_message = "every capability item should carry a non-empty tls_version in {TLSv1.0, TLSv1.1, TLSv1.2, TLSv1.3}, got: ${jsonencode([for item in data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities : item.tls_version])}"
  }

  # --- each TLS version ships at least one cipher suite, all of them non-empty strings ---
  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities :
      item.ciphers != null && length(item.ciphers) > 0
    ])
    error_message = "every TLS version capability should list at least one supported cipher suite, got: ${jsonencode([for item in data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities : item.ciphers])}"
  }

  assert {
    condition = alltrue(flatten([
      for item in data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities : [
        for cipher in item.ciphers : cipher != null && cipher != ""
      ]
    ]))
    error_message = "cipher suite entries should all be non-empty cipher suite names, got: ${jsonencode([for item in data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities : item.ciphers])}"
  }

  # --- tls versions are distinct (one capability object per TLS version) ---
  assert {
    condition = length(distinct([
      for item in data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities :
      item.tls_version
    ])) == length(data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities)
    error_message = "each TLS version should appear exactly once in security_policy_capabilities, got: ${jsonencode([for item in data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities : item.tls_version])}"
  }

  # --- modern TLS 1.2 is expected to be supported by the ALB service ---
  assert {
    condition = contains([
      for item in data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities :
      item.tls_version
    ], "TLSv1.2")
    error_message = "the returned capabilities should include TLSv1.2, got: ${jsonencode([for item in data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities : item.tls_version])}"
  }
}

run "repeat_query_is_stable" {
  command = apply

  # Re-reading the same parameterless capability query must yield a different
  # random token id but an identical capability list (the cloud capability set
  # is expected to be stable within the same region).
  assert {
    condition     = data.tencentcloud_alb_security_policy_capabilities.this.id != "" && data.tencentcloud_alb_security_policy_capabilities.this.id != run.query_security_policy_capabilities.id
    error_message = "a repeated query should mint a fresh non-empty random token id, got: ${data.tencentcloud_alb_security_policy_capabilities.this.id} (previous: ${run.query_security_policy_capabilities.id})"
  }

  assert {
    condition     = length(data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities) == run.query_security_policy_capabilities.capability_count
    error_message = "a repeated query should return the same number of TLS version capabilities, expected ${run.query_security_policy_capabilities.capability_count}, got: ${length(data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities)}"
  }

  assert {
    condition     = jsonencode(sort([for item in data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities : item.tls_version])) == jsonencode(run.query_security_policy_capabilities.tls_versions)
    error_message = "a repeated query should return the same TLS version set, expected ${jsonencode(run.query_security_policy_capabilities.tls_versions)}, got: ${jsonencode(sort([for item in data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities : item.tls_version]))}"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_security_policy_capabilities.this.security_policy_capabilities :
      item.ciphers != null && length(item.ciphers) > 0
    ])
    error_message = "every TLS version capability should still list at least one cipher suite on the repeated query"
  }
}

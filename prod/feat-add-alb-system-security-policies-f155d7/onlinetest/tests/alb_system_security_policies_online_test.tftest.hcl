# Online tests for the tencentcloud_alb_system_security_policies data source
# (DescribeSystemSecurityPolicies, alb v2025-10-30).
#
# No override_data / mock values are used: each run block applies the data
# block against the real cloud API and asserts the actual
# DescribeSystemSecurityPolicies response. The API takes no request
# parameters and is a pure read, so nothing is created or destroyed in the
# account.

run "query_all_system_security_policies" {
  command = apply

  # --- state id: provider-minted random token (resource_id = fwHelper.BuildToken()) ---
  assert {
    condition     = data.tencentcloud_alb_system_security_policies.all.id != null && data.tencentcloud_alb_system_security_policies.all.id != ""
    error_message = "data source id should be a non-empty provider-minted token, got: ${data.tencentcloud_alb_system_security_policies.all.id}"
  }

  # --- the account/region must expose at least one system security policy ---
  assert {
    condition     = length(data.tencentcloud_alb_system_security_policies.all.security_policies) > 0
    error_message = "DescribeSystemSecurityPolicies should return at least one system security policy, got an empty list"
  }

  # --- every item exposes the documented attributes ---
  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_system_security_policies.all.security_policies :
      can(item.security_policy_id) && can(item.security_policy_name) && can(item.status) &&
      can(item.ciphers) && can(item.tls_versions) && can(item.create_time) && can(item.tags)
    ])
    error_message = "every security policy item should expose security_policy_id / security_policy_name / status / ciphers / tls_versions / create_time / tags"
  }

  # --- security_policy_id follows the documented format: tls- + 8 alphanumeric chars ---
  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_system_security_policies.all.security_policies :
      item.security_policy_id != null && can(regex("^tls-[A-Za-z0-9]{8}$", item.security_policy_id))
    ])
    error_message = "every security_policy_id should match tls- followed by 8 alphanumeric characters, got: ${jsonencode([for item in data.tencentcloud_alb_system_security_policies.all.security_policies : item.security_policy_id])}"
  }

  # --- security policy ids are unique within the list ---
  assert {
    condition = length(distinct([
      for item in data.tencentcloud_alb_system_security_policies.all.security_policies :
      item.security_policy_id
    ])) == length(data.tencentcloud_alb_system_security_policies.all.security_policies)
    error_message = "each security_policy_id should appear exactly once in security_policies, got: ${jsonencode([for item in data.tencentcloud_alb_system_security_policies.all.security_policies : item.security_policy_id])}"
  }

  # --- policy name is a non-empty string for every system policy ---
  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_system_security_policies.all.security_policies :
      item.security_policy_name != null && length(item.security_policy_name) >= 2
    ])
    error_message = "every security policy should carry a non-empty security_policy_name (>= 2 chars), got: ${jsonencode([for item in data.tencentcloud_alb_system_security_policies.all.security_policies : item.security_policy_name])}"
  }

  # --- status is a non-empty string (documented to be Active for available policies) ---
  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_system_security_policies.all.security_policies :
      item.status != null && item.status != ""
    ])
    error_message = "every security policy should carry a non-empty status, got: ${jsonencode([for item in data.tencentcloud_alb_system_security_policies.all.security_policies : item.status])}"
  }

  # --- every policy lists at least one TLS version, all in the documented enum ---
  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_system_security_policies.all.security_policies :
      item.tls_versions != null && length(item.tls_versions) > 0
    ])
    error_message = "every security policy should list at least one TLS version, got: ${jsonencode([for item in data.tencentcloud_alb_system_security_policies.all.security_policies : item.tls_versions])}"
  }

  assert {
    condition = alltrue(flatten([
      for item in data.tencentcloud_alb_system_security_policies.all.security_policies : [
        for v in item.tls_versions : v != null && can(regex("^TLSv1\\.[0-3]$", v))
      ]
    ]))
    error_message = "every tls_versions entry should be one of TLSv1.0/TLSv1.1/TLSv1.2/TLSv1.3, got: ${jsonencode([for item in data.tencentcloud_alb_system_security_policies.all.security_policies : item.tls_versions])}"
  }

  # --- every policy lists at least one cipher suite, all of them non-empty strings ---
  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_system_security_policies.all.security_policies :
      item.ciphers != null && length(item.ciphers) > 0
    ])
    error_message = "every security policy should list at least one supported cipher suite, got: ${jsonencode([for item in data.tencentcloud_alb_system_security_policies.all.security_policies : item.ciphers])}"
  }

  assert {
    condition = alltrue(flatten([
      for item in data.tencentcloud_alb_system_security_policies.all.security_policies : [
        for c in item.ciphers : c != null && c != ""
      ]
    ]))
    error_message = "cipher suite entries should all be non-empty cipher suite names, got: ${jsonencode([for item in data.tencentcloud_alb_system_security_policies.all.security_policies : item.ciphers])}"
  }

  # --- tags, when present, must carry both tag_key and tag_value ---
  assert {
    condition = alltrue(flatten([
      for item in data.tencentcloud_alb_system_security_policies.all.security_policies : [
        for t in item.tags : can(t.tag_key) && can(t.tag_value)
      ]
    ]))
    error_message = "every tag entry should expose both tag_key and tag_value"
  }
}

run "repeat_query_is_stable" {
  command = apply

  # Re-reading the same parameterless list query must yield a different random
  # token id but an identical set of system security policies (system policies
  # are platform-managed and stable within the same region).
  assert {
    condition     = data.tencentcloud_alb_system_security_policies.all.id != "" && data.tencentcloud_alb_system_security_policies.all.id != run.query_all_system_security_policies.id
    error_message = "a repeated query should mint a fresh non-empty random token id, got: ${data.tencentcloud_alb_system_security_policies.all.id} (previous: ${run.query_all_system_security_policies.id})"
  }

  assert {
    condition     = length(data.tencentcloud_alb_system_security_policies.all.security_policies) == run.query_all_system_security_policies.policy_count
    error_message = "a repeated query should return the same number of system security policies, expected ${run.query_all_system_security_policies.policy_count}, got: ${length(data.tencentcloud_alb_system_security_policies.all.security_policies)}"
  }

  assert {
    condition     = jsonencode(sort([for item in data.tencentcloud_alb_system_security_policies.all.security_policies : item.security_policy_id])) == jsonencode(run.query_all_system_security_policies.policy_ids)
    error_message = "a repeated query should return the same security policy id set, expected ${jsonencode(run.query_all_system_security_policies.policy_ids)}, got: ${jsonencode(sort([for item in data.tencentcloud_alb_system_security_policies.all.security_policies : item.security_policy_id]))}"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_system_security_policies.all.security_policies :
      item.tls_versions != null && length(item.tls_versions) > 0 && item.ciphers != null && length(item.ciphers) > 0
    ])
    error_message = "every system security policy should still list its tls_versions and ciphers on the repeated query"
  }
}

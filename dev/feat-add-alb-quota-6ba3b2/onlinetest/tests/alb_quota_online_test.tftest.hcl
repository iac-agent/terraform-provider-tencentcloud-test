# Online tests for the tencentcloud_alb_quota data source
# (DescribeQuota, alb v2025-10-30).
#
# No override_data / mock values are used: the run blocks apply the data source
# against the real cloud API and assert the actual DescribeQuota response.
# DescribeQuota is a pure read (no create/update/delete), so the two run blocks
# cover the Read path with two different filter sets.

run "query_alb_quota" {
  command = apply

  # --- identity: state id is a non-empty random token ---
  assert {
    condition     = data.tencentcloud_alb_quota.example.id != null && data.tencentcloud_alb_quota.example.id != ""
    error_message = "data source id should be a non-empty random token"
  }

  # --- required / optional input fields are kept in state ---
  assert {
    condition     = data.tencentcloud_alb_quota.example.quota_types == var.quota_types
    error_message = "quota_types should read back the configured values, got: ${jsonencode(data.tencentcloud_alb_quota.example.quota_types)}"
  }

  assert {
    condition     = data.tencentcloud_alb_quota.example.display_fields == var.display_fields
    error_message = "display_fields should read back the configured values, got: ${jsonencode(data.tencentcloud_alb_quota.example.display_fields)}"
  }

  # --- computed quotas from the real cloud ---
  assert {
    condition     = length(data.tencentcloud_alb_quota.example.quotas) > 0
    error_message = "DescribeQuota should return at least one quota record for the requested quota_types"
  }

  assert {
    condition     = alltrue([for q in data.tencentcloud_alb_quota.example.quotas : contains(var.quota_types, q.quota_type)])
    error_message = "every returned quota_type should be one of the requested quota_types, got: ${jsonencode([for q in data.tencentcloud_alb_quota.example.quotas : q.quota_type])}"
  }

  assert {
    condition     = anytrue([for q in data.tencentcloud_alb_quota.example.quotas : q.quota_type == var.quota_types[0]])
    error_message = "quota response should include the first requested quota type ${var.quota_types[0]}"
  }

  assert {
    condition     = alltrue([for q in data.tencentcloud_alb_quota.example.quotas : q.limit != null && q.limit > 0])
    error_message = "every returned quota should have a positive limit, got: ${jsonencode([for q in data.tencentcloud_alb_quota.example.quotas : q.limit])}"
  }

  assert {
    condition     = alltrue([for q in data.tencentcloud_alb_quota.example.quotas : q.used != null && q.used >= 0])
    error_message = "used should be returned as a non-negative number when display_fields includes used"
  }

  # available may be null when the cloud cannot compute it, but when returned it
  # must be non-negative and equal to limit - used.
  assert {
    condition = alltrue([for q in data.tencentcloud_alb_quota.example.quotas :
      q.available == null ? true : (q.available >= 0 && q.available == q.limit - q.used)
    ])
    error_message = "available should be non-negative and equal limit - used when returned, got: ${jsonencode([for q in data.tencentcloud_alb_quota.example.quotas : q.available])}"
  }
}

# Second run shares state with the first one and re-reads with a narrower
# filter set (data sources have no Update; this verifies the Read path honours
# changed filter inputs).
run "query_alb_quota_with_used_only" {
  command = apply

  variables {
    quota_types    = ["alb_quota_loadbalancers_num"]
    display_fields = ["used"]
    resource_ids   = []
  }

  assert {
    condition     = data.tencentcloud_alb_quota.example.id != null && data.tencentcloud_alb_quota.example.id != ""
    error_message = "data source id should stay a non-empty random token on re-read"
  }

  assert {
    condition     = data.tencentcloud_alb_quota.example.quota_types == ["alb_quota_loadbalancers_num"]
    error_message = "quota_types should read back the overridden value, got: ${jsonencode(data.tencentcloud_alb_quota.example.quota_types)}"
  }

  assert {
    condition     = data.tencentcloud_alb_quota.example.display_fields == ["used"]
    error_message = "display_fields should read back the overridden value, got: ${jsonencode(data.tencentcloud_alb_quota.example.display_fields)}"
  }

  assert {
    condition     = length(data.tencentcloud_alb_quota.example.quotas) > 0
    error_message = "DescribeQuota should return at least one quota record for alb_quota_loadbalancers_num"
  }

  assert {
    condition     = alltrue([for q in data.tencentcloud_alb_quota.example.quotas : q.quota_type == "alb_quota_loadbalancers_num"])
    error_message = "all returned records should match the single requested quota type, got: ${jsonencode([for q in data.tencentcloud_alb_quota.example.quotas : q.quota_type])}"
  }

  assert {
    condition     = alltrue([for q in data.tencentcloud_alb_quota.example.quotas : q.limit != null && q.limit > 0])
    error_message = "every returned quota should have a positive limit"
  }

  assert {
    condition     = alltrue([for q in data.tencentcloud_alb_quota.example.quotas : q.used != null && q.used >= 0])
    error_message = "used should be returned as a non-negative number when display_fields includes used"
  }
}

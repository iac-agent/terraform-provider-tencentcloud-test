# Mock tests for tencentcloud_antiddos_protection.
#
# override_resource stands in for the provider CRUD callbacks (CreateProtection
# then the DescribeProtections read-back): the resource id is the ProtectionId
# returned by CreateProtection, name/protection_level/tags are the read-back
# values. The provider CRUD itself is not executed under override, so the
# assertions below cover config acceptance (schema validation), state
# composition, the id plan modifier and the in-place update plan; the mocked
# values are self-invented placeholders and never bypass an assertion.

override_resource {
  target = tencentcloud_antiddos_protection.full
  values = {
    id               = "bgp-mock0001"
    name             = "tf-mock-protection"
    protection_level = "advanced"
    tags = [
      {
        tag_key   = "env"
        tag_value = "test"
      },
      {
        tag_key   = "owner"
        tag_value = "iacp"
      },
    ]
  }
}

override_resource {
  target = tencentcloud_antiddos_protection.minimal
  values = {
    id               = "bgp-mock0002"
    name             = "tf-mock-protection-minimal"
    protection_level = null
    tags             = null
  }
}

# Schema-level check: the full configuration (name + protection_level + two
# tags) passes provider plan validation.
run "plan_full_config" {
  command = plan

  assert {
    condition     = tencentcloud_antiddos_protection.full.name == "tf-mock-protection"
    error_message = "name should be accepted during plan"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.full.protection_level == "advanced"
    error_message = "protection_level should accept the advanced enum value during plan"
  }

  assert {
    condition     = length(tencentcloud_antiddos_protection.full.tags) == 2 && tencentcloud_antiddos_protection.full.tags[0].tag_key == "env" && tencentcloud_antiddos_protection.full.tags[1].tag_value == "iacp"
    error_message = "tags should hold the two configured key/value entries"
  }
}

# Schema-level check: only the Required attribute `name` is needed; the
# Optional protection_level and tags may stay unset.
run "plan_minimal_config" {
  command = plan

  assert {
    condition     = tencentcloud_antiddos_protection.minimal.name == "tf-mock-protection-minimal"
    error_message = "name should be accepted during plan"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.minimal.protection_level == null && tencentcloud_antiddos_protection.minimal.tags == null
    error_message = "optional protection_level and tags should stay unset when omitted"
  }
}

# apply+override: id comes from the mocked CreateProtection ProtectionId; the
# other attributes are the mocked DescribeProtections read-back values.
run "create_full_protection" {
  command = apply

  assert {
    condition     = tencentcloud_antiddos_protection.full.id == "bgp-mock0001" && output.full_id == "bgp-mock0001"
    error_message = "resource id and output should expose the mocked ProtectionId returned by CreateProtection"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.full.name == "tf-mock-protection" && tencentcloud_antiddos_protection.full.protection_level == "advanced"
    error_message = "name and protection_level should be the mocked DescribeProtections read-back values"
  }

  assert {
    condition     = length(tencentcloud_antiddos_protection.full.tags) == 2 && tencentcloud_antiddos_protection.full.tags[0].tag_key == "env" && tencentcloud_antiddos_protection.full.tags[0].tag_value == "test" && tencentcloud_antiddos_protection.full.tags[1].tag_key == "owner" && tencentcloud_antiddos_protection.full.tags[1].tag_value == "iacp"
    error_message = "tags in state should be the two mocked read-back entries"
  }
}

# apply+override: minimal configuration, Optional attributes unset in both the
# config and the mocked read-back.
run "create_minimal_protection" {
  command = apply

  assert {
    condition     = tencentcloud_antiddos_protection.minimal.id == "bgp-mock0002" && output.minimal_id == "bgp-mock0002"
    error_message = "minimal resource id and output should expose the mocked ProtectionId"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.minimal.name == "tf-mock-protection-minimal"
    error_message = "name should be retained from the mocked read-back"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.minimal.protection_level == null && tencentcloud_antiddos_protection.minimal.tags == null
    error_message = "unset protection_level and tags should stay null in state"
  }
}

# Change `name` only: it is an updatable attribute (ModifyProtection), so the
# plan keeps the existing id instead of replacing the instance.
run "plan_update_name_in_place" {
  command = plan

  variables {
    protection_name = "tf-mock-protection-renamed"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.full.name == "tf-mock-protection-renamed"
    error_message = "name should be updated in the plan to the new configured value"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.full.id == "bgp-mock0001"
    error_message = "changing name must be an in-place update, the id should be carried over from state"
  }
}

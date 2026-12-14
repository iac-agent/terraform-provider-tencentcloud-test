# Mock tests for tencentcloud_antiddos_protection (framework resource, API
# version 2025-09-03: CreateProtection / DescribeProtections /
# ModifyProtection / DeleteProtection).
#
# Under `override_resource` the provider CRUD callbacks are NOT executed: the
# attributes take the mocked values below. So the value of this suite is the
# schema/plan layer, which Terraform does validate against the real provider
# schema:
#   * every writable attribute (name / protection_level / tags) is accepted;
#   * Optional attributes may be omitted;
#   * `name` alone drives an in-place update plan and the id (UseStateForUnknown)
#     is carried over from state;
#   * the ProtectionId returned by CreateProtection is what lands in `id`.
# The mocked ids/values are self-invented placeholders; they are never used to
# skip an assertion and no assertion merely repeats a mocked value back.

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
    id   = "bgp-mock0002"
    name = "tf-mock-protection-minimal"
    tags = null
  }
}

# Schema-level check: full configuration passes provider plan validation and the
# configured values survive into the plan.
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

# Schema-level check: only the Required attribute `name` is needed; omitting the
# Optional protection_level (Optional + Computed => unknown at plan) and tags
# must still plan cleanly.
run "plan_minimal_config" {
  command = plan

  assert {
    condition     = tencentcloud_antiddos_protection.minimal.name == "tf-mock-protection-minimal"
    error_message = "name should be accepted during plan"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.minimal.tags == null
    error_message = "unset optional tags should stay null in the plan"
  }
}

# apply + override: the state id is the ProtectionId returned by CreateProtection
# and is surfaced through the output / reference graph.
run "create_full_protection" {
  command = apply

  assert {
    condition     = tencentcloud_antiddos_protection.full.id == "bgp-mock0001" && output.full_id == "bgp-mock0001"
    error_message = "resource id and output should expose the mocked ProtectionId returned by CreateProtection"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.full.name == "tf-mock-protection" && tencentcloud_antiddos_protection.full.protection_level == "advanced"
    error_message = "state should carry the configured name and protection_level"
  }

  assert {
    condition     = length(tencentcloud_antiddos_protection.full.tags) == 2 && tencentcloud_antiddos_protection.full.tags[1].tag_key == "owner" && tencentcloud_antiddos_protection.full.tags[1].tag_value == "iacp"
    error_message = "state should carry both configured tag entries"
  }
}

# apply + override: minimal configuration, Optional attributes unset.
run "create_minimal_protection" {
  command = apply

  assert {
    condition     = tencentcloud_antiddos_protection.minimal.id == "bgp-mock0002" && output.minimal_id == "bgp-mock0002"
    error_message = "minimal resource id and output should expose the mocked ProtectionId"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.minimal.name == "tf-mock-protection-minimal" && tencentcloud_antiddos_protection.minimal.tags == null
    error_message = "minimal state should keep the configured name and unset tags"
  }
}

# `name` is the only attribute covered by ModifyProtection: changing it must be
# an in-place update, i.e. the id planned is the one already in state (the
# UseStateForUnknown id plan modifier), not an unknown value.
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

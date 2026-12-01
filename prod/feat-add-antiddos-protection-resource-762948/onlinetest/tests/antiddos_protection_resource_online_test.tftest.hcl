# Online tests for tencentcloud_antiddos_protection_resource (attachment,
# antiddos v2025-09-03).
#
# No override_resource / mock here: every assertion below reads the real cloud
# answer. The resource is pure binding:
#   create -> ModifyProtectionResource (Mode=APPEND)
#   read   -> DescribeProtectionResources (by protection_id)
#   delete -> ModifyProtectionResource (Mode=REMOVE), which only unbinds the
#             protection relation. The protected cloud resource and the
#             protection instance themselves are never created or deleted here,
#             so the run is fully destroyable with no residue.

run "apply_antiddos_protection_resource" {
  command = apply

  # The composite id is composed parent-first from the two identity segments
  # once ModifyProtectionResource succeeds.
  assert {
    condition     = length(tencentcloud_antiddos_protection_resource.example.id) > 0
    error_message = "protection resource id should not be empty after create, got: ${tencentcloud_antiddos_protection_resource.example.id}"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.example.id == "${tencentcloud_antiddos_protection_resource.example.protection_id}#${tencentcloud_antiddos_protection_resource.example.resource}"
    error_message = "id should be the composite protection_id#resource, got: ${tencentcloud_antiddos_protection_resource.example.id}"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.example.id == "${var.protection_id}#${var.protected_resource}"
    error_message = "id should be built from the configured protection instance and six-part resource identifier, got: ${tencentcloud_antiddos_protection_resource.example.id}"
  }

  # protection_id / resource are the attachment identity, echoed back unchanged.
  assert {
    condition     = tencentcloud_antiddos_protection_resource.example.protection_id == var.protection_id
    error_message = "protection_id should match the configured protection instance, got: ${tencentcloud_antiddos_protection_resource.example.protection_id}"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.example.resource == var.protected_resource
    error_message = "resource should keep the configured six-part qcs:: identifier, got: ${tencentcloud_antiddos_protection_resource.example.resource}"
  }

  # The configured six-part identifier really is a qcs:: resource string.
  assert {
    condition     = can(regex("^qcs::[a-z0-9]+:.*:uin/[0-9]+:", tencentcloud_antiddos_protection_resource.example.resource))
    error_message = "resource should follow the six-part qcs::<product>:<region>:uin/<uin>:<type>/<id> format, got: ${tencentcloud_antiddos_protection_resource.example.resource}"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.example.conflict_strategy == "REJECT"
    error_message = "the explicitly configured conflict_strategy should be kept in state, got: ${tencentcloud_antiddos_protection_resource.example.conflict_strategy}"
  }

  assert {
    condition     = output.protection_resource_id == tencentcloud_antiddos_protection_resource.example.id
    error_message = "the output should expose the composite attachment id"
  }

  # Post-create read-back went through DescribeProtectionResources: if the
  # binding had not been found in the protection instance's resource list the
  # provider would have failed the apply, and Read would have dropped the
  # resource from state (making the id below unavailable on a follow-up run).
  assert {
    condition     = length(split("#", tencentcloud_antiddos_protection_resource.example.id)[0]) > 0 && length(split("#", tencentcloud_antiddos_protection_resource.example.id)[1]) > 0
    error_message = "both segments of the composite id must be readable after the describe-based refresh, got: ${tencentcloud_antiddos_protection_resource.example.id}"
  }
}

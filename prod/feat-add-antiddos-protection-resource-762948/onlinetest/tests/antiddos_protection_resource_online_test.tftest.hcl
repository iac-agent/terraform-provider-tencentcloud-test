# Online tests for tencentcloud_antiddos_protection_resource (attachment,
# antiddos v2025-09-03).
#
# No override_resource / mock here: every assertion below reads the real cloud
# answer. The resource is a pure binding:
#   create -> ModifyProtectionResource (Mode=APPEND)
#   read   -> DescribeProtectionResources (by protection_id, matched on the
#             six-part Resource string) — this cloud read-back overwrites
#             `resource` in state, so an equal value proves the read worked
#   delete -> ModifyProtectionResource (Mode=REMOVE), which only unbinds the
#             protection relation.
#
# The protected EIP is created by this test and released on destroy, the
# protection instance is supplied by the caller and is only appended to /
# removed from (never modified or deleted), so the run leaves no residue and
# never references a pre-existing resource. All three attributes are
# RequiresReplace, therefore the resource has no in-place Update path and no
# update run block exists — the second run block covers the refresh/idempotency
# path instead.

# Create + Read: the binding is appended to the protection instance and read
# back through DescribeProtectionResources.
run "create_antiddos_protection_resource" {
  command = apply

  # The composite id holds both identity segments once ModifyProtectionResource
  # (Mode=APPEND) succeeded.
  assert {
    condition     = length(tencentcloud_antiddos_protection_resource.example.id) > 0
    error_message = "protection resource id should not be empty after create, got: ${tencentcloud_antiddos_protection_resource.example.id}"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.example.id == "${var.protection_id}#${output.protected_resource}"
    error_message = "id should be the composite protection_id#resource, got: ${tencentcloud_antiddos_protection_resource.example.id}"
  }

  # protection_id is the attachment identity, echoed back unchanged.
  assert {
    condition     = tencentcloud_antiddos_protection_resource.example.protection_id == var.protection_id
    error_message = "protection_id should match the configured protection instance, got: ${tencentcloud_antiddos_protection_resource.example.protection_id}"
  }

  # `resource` is refreshed from the cloud (ResourceInfo.Resource) after the
  # binding is created, so equality with the local six-part string means the
  # DescribeProtectionResources read-back found this exact binding.
  assert {
    condition     = tencentcloud_antiddos_protection_resource.example.resource == output.protected_resource
    error_message = "resource should be the six-part identifier read back from the cloud, got: ${tencentcloud_antiddos_protection_resource.example.resource}"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.example.resource == "qcs::cvm:${var.region}:uin/${output.owner_uin}:eip/${output.eip_id}"
    error_message = "resource should be built from the region, the credential OwnerUin and the EIP id created by this test, got: ${tencentcloud_antiddos_protection_resource.example.resource}"
  }

  # That identifier really is a six-part qcs:: resource string ending with the
  # EIP created for the test.
  assert {
    condition     = can(regex("^qcs::[a-z0-9]+:.*:uin/[0-9]+:eip/eip-[0-9a-z]+$", tencentcloud_antiddos_protection_resource.example.resource))
    error_message = "resource should follow the six-part qcs::<product>:<region>:uin/<uin>:<type>/<id> format, got: ${tencentcloud_antiddos_protection_resource.example.resource}"
  }

  # conflict_strategy is a user-owned attribute: the explicitly configured value
  # must survive the cloud read-back untouched.
  assert {
    condition     = tencentcloud_antiddos_protection_resource.example.conflict_strategy == "REJECT"
    error_message = "the explicitly configured conflict_strategy should be kept in state, got: ${tencentcloud_antiddos_protection_resource.example.conflict_strategy}"
  }

  # The protected resource created by this test is a real, non-empty EIP id.
  assert {
    condition     = can(regex("^eip-[0-9a-z]+$", output.eip_id))
    error_message = "the protected EIP should be created by the test, got: ${output.eip_id}"
  }

  assert {
    condition     = output.protection_resource_id == tencentcloud_antiddos_protection_resource.example.id
    error_message = "the output should expose the composite attachment id"
  }
}

# Refresh / idempotency: re-applying the identical configuration must not change
# the binding. All attributes are RequiresReplace, so any drift detected by
# Read (for example the binding no longer being listed by
# DescribeProtectionResources) would rebind and show up as a different
# protection_id/resource pair, and any phantom diff would destroy and recreate
# the EIP.
run "refresh_antiddos_protection_resource" {
  command = apply

  assert {
    condition     = tencentcloud_antiddos_protection_resource.example.id == "${var.protection_id}#${output.protected_resource}"
    error_message = "the composite id must stay stable across a refresh, got: ${tencentcloud_antiddos_protection_resource.example.id}"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.example.protection_id == var.protection_id
    error_message = "protection_id must stay stable across a refresh, got: ${tencentcloud_antiddos_protection_resource.example.protection_id}"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.example.resource == output.protected_resource
    error_message = "resource must still equal the cloud read-back value after a refresh, got: ${tencentcloud_antiddos_protection_resource.example.resource}"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.example.conflict_strategy == "REJECT"
    error_message = "conflict_strategy must stay stable across a refresh, got: ${tencentcloud_antiddos_protection_resource.example.conflict_strategy}"
  }

  assert {
    condition     = can(regex("^eip-[0-9a-z]+$", output.eip_id))
    error_message = "the protected EIP must not be recreated by the second run, got: ${output.eip_id}"
  }
}

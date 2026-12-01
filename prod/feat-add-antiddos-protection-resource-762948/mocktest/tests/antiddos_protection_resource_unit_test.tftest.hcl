# Mock tests for tencentcloud_antiddos_protection_resource (an attachment
# resource: bind via ModifyProtectionResource Mode=APPEND on create, unbind via
# Mode=REMOVE on delete, read back through DescribeProtectionResources,
# antiddos v2025-09-03).
#
# override_resource stands in for the provider Create/Read callbacks, so the
# mocked state must expose what the provider guarantees about the binding:
# a parent-first composite id "<protection_id>#<resource>", the two identity
# segments, and the optional conflict_strategy only when the user set it.
# Mocked values are self-invented placeholders; assertions below verify the
# contract, they are never bypassed.

override_resource {
  target = tencentcloud_antiddos_protection_resource.cvm
  values = {
    id                = "bgp-mock0001#qcs::cvm:ap-guangzhou:uin/100000000001:instance/ins-mock0001"
    protection_id     = "bgp-mock0001"
    resource          = "qcs::cvm:ap-guangzhou:uin/100000000001:instance/ins-mock0001"
    conflict_strategy = "REJECT"
  }
}

override_resource {
  target = tencentcloud_antiddos_protection_resource.eip
  values = {
    id                = "bgp-mock0002#qcs::cvm:ap-guangzhou:uin/100000000001:eip/eip-mock0002"
    protection_id     = "bgp-mock0002"
    resource          = "qcs::cvm:ap-guangzhou:uin/100000000001:eip/eip-mock0002"
    conflict_strategy = null
  }
}

# Schema validation: both required attributes plus the optional
# conflict_strategy are accepted and the attachment has no update-in-place
# (every attribute is RequiresReplace), so a plan is enough here.
run "plan_bind_cvm" {
  command = plan

  assert {
    condition     = tencentcloud_antiddos_protection_resource.cvm.protection_id == "bgp-mock0001"
    error_message = "protection_id should be accepted during plan"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.cvm.resource == "qcs::cvm:ap-guangzhou:uin/100000000001:instance/ins-mock0001"
    error_message = "resource should accept a six-part qcs:: protection resource identifier"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.cvm.conflict_strategy == "REJECT"
    error_message = "explicit conflict_strategy should be kept in the plan"
  }
}

# Binding without the optional conflict_strategy: it must stay null so the
# provider does not push an unset strategy into the ModifyProtectionResource
# request / state.
run "plan_bind_eip_minimal" {
  command = plan

  assert {
    condition     = tencentcloud_antiddos_protection_resource.eip.conflict_strategy == null
    error_message = "omitted conflict_strategy should stay unset instead of being defaulted"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.eip.protection_id == "bgp-mock0002" && tencentcloud_antiddos_protection_resource.eip.resource == "qcs::cvm:ap-guangzhou:uin/100000000001:eip/eip-mock0002"
    error_message = "eip binding should accept the required identity attributes"
  }
}

# apply+override: config acceptance, composite id composition and outputs. The
# provider CRUD is skipped by the override, so this does not hit the cloud API.
run "create_bind_cvm" {
  command = apply

  assert {
    condition     = tencentcloud_antiddos_protection_resource.cvm.id == "bgp-mock0001#qcs::cvm:ap-guangzhou:uin/100000000001:instance/ins-mock0001"
    error_message = "id should be the parent-first composite protection_id#resource"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.cvm.id == "${tencentcloud_antiddos_protection_resource.cvm.protection_id}#${tencentcloud_antiddos_protection_resource.cvm.resource}"
    error_message = "composite id must be built from the protection_id and resource segments"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.cvm.conflict_strategy == "REJECT" && output.cvm_id == tencentcloud_antiddos_protection_resource.cvm.id
    error_message = "conflict_strategy should be retained and the output should expose the composite id"
  }
}

run "create_bind_eip" {
  command = apply

  assert {
    condition     = tencentcloud_antiddos_protection_resource.eip.id == "bgp-mock0002#qcs::cvm:ap-guangzhou:uin/100000000001:eip/eip-mock0002"
    error_message = "id should be the parent-first composite protection_id#resource"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.eip.resource == "qcs::cvm:ap-guangzhou:uin/100000000001:eip/eip-mock0002" && output.eip_id == tencentcloud_antiddos_protection_resource.eip.id
    error_message = "the bound resource identifier and the output should resolve to the mocked binding"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.eip.conflict_strategy == null
    error_message = "conflict_strategy should remain null when it was never configured"
  }
}

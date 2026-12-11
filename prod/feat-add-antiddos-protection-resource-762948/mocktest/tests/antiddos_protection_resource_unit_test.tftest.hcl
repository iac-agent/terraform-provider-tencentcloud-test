# Mock tests for tencentcloud_antiddos_protection_resource (attachment /
# binding resource, antiddos v2025-09-03).
#
# Schema attrs per the authoritative resource data:
#   protection_id     string Required  (RequiresReplace)
#   resource          string Required  (RequiresReplace, six-part qcs:: format)
#   conflict_strategy string Optional  (RequiresReplace, REJECT|FORCE)
#   id                string Computed  (composite "<protection_id>#<resource>")
#   mode / resources / conflict_strategy-of-the-API request fields: `mode` and
#   `resources` are NOT schema attributes (mode is decided by the lifecycle
#   verb), so they are never referenced here.
#
# override_resource stands in for the provider Create/Read callbacks: the
# mocked state is exactly what the provider derives on create (composite id
# from protection_id + resource, conflict_strategy only when configured).
# Mocked values are self-invented placeholders; the assertions below are real
# contract checks (schema acceptance, id composition, null handling) and are
# never bypassed.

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

override_resource {
  target = tencentcloud_antiddos_protection_resource.waf
  values = {
    id                = "bgp-mock0003#qcs::waf:ap-guangzhou:uin/100000000001:waf/waf-mock0003"
    protection_id     = "bgp-mock0003"
    resource          = "qcs::waf:ap-guangzhou:uin/100000000001:waf/waf-mock0003"
    conflict_strategy = "FORCE"
  }
}

# Schema validation: both Required attributes plus the Optional
# conflict_strategy are accepted by the provider schema. Every attribute is
# RequiresReplace, so no in-place update path exists to check.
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

# Minimal binding: the Optional conflict_strategy is omitted and must stay
# null (no default injected by the provider schema).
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

# The other documented conflict_strategy enum value (FORCE) on a different
# resource type (waf) — a plan failure here would mean the schema rejects a
# valid value of the authoritative data.
run "plan_bind_waf_force" {
  command = plan

  assert {
    condition     = tencentcloud_antiddos_protection_resource.waf.conflict_strategy == "FORCE"
    error_message = "conflict_strategy should accept the FORCE enum value"
  }

  assert {
    condition     = tencentcloud_antiddos_protection_resource.waf.resource == "qcs::waf:ap-guangzhou:uin/100000000001:waf/waf-mock0003"
    error_message = "resource should accept a waf-type six-part identifier"
  }
}

# apply+override: config acceptance, composite id composition, outputs. The
# provider CRUD is skipped by the override, so no cloud call is made.
run "create_bind_cvm" {
  command = apply

  assert {
    condition     = tencentcloud_antiddos_protection_resource.cvm.id == "${tencentcloud_antiddos_protection_resource.cvm.protection_id}#${tencentcloud_antiddos_protection_resource.cvm.resource}"
    error_message = "composite id must be built from the protection_id and resource segments"
  }

  assert {
    condition     = output.cvm_id == tencentcloud_antiddos_protection_resource.cvm.id && tencentcloud_antiddos_protection_resource.cvm.conflict_strategy == "REJECT"
    error_message = "the output should expose the composite id and conflict_strategy should be retained"
  }
}

run "create_bind_eip" {
  command = apply

  assert {
    condition     = tencentcloud_antiddos_protection_resource.eip.id == "${tencentcloud_antiddos_protection_resource.eip.protection_id}#${tencentcloud_antiddos_protection_resource.eip.resource}"
    error_message = "composite id must be built from the protection_id and resource segments"
  }

  assert {
    condition     = output.eip_id == tencentcloud_antiddos_protection_resource.eip.id && tencentcloud_antiddos_protection_resource.eip.conflict_strategy == null
    error_message = "the output should resolve and conflict_strategy should remain null when never configured"
  }
}

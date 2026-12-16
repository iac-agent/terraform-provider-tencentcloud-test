# Mocked cloud state for tencentcloud_sqlserver_instance_tde
# (ModifyInstanceEncryptAttributes / DescribeDBInstancesAttribute).
# Values are self-invented mocks; asserts verify that the configuration (including the
# newly added key_id / key_region params) is accepted by the provider schema,
# computed attributes resolve, and outputs are parseable.

override_resource {
  target = tencentcloud_sqlserver_instance_tde.full
  values = {
    id                      = "mssql-mock-tde-0001"
    instance_id             = "mssql-mock-tde-0001"
    certificate_attribution = "kms"
    quote_uin               = "100000000001"
    key_id                  = "mock-kms-key-id-0001"
    key_region              = "ap-guangzhou"
    cmk_id                  = "mock-cmk-id-0001"
    cmk_region              = "ap-guangzhou"
  }
}

override_resource {
  target = tencentcloud_sqlserver_instance_tde.minimal
  values = {
    id                      = "mssql-mock-tde-0002"
    instance_id             = "mssql-mock-tde-0002"
    certificate_attribution = "self"
    cmk_id                  = "mock-cmk-id-0002"
    cmk_region              = "ap-guangzhou"
  }
}

# Full configuration with new key_id / key_region: config accepted, computed attrs & outputs resolve
run "full_kms_params_apply" {
  command = apply

  assert {
    condition     = tencentcloud_sqlserver_instance_tde.full.id == "mssql-mock-tde-0001"
    error_message = "resource id should be the mocked instance id"
  }

  assert {
    condition     = tencentcloud_sqlserver_instance_tde.full.key_id == "mock-kms-key-id-0001" && tencentcloud_sqlserver_instance_tde.full.key_region == "ap-guangzhou"
    error_message = "new optional params key_id / key_region should keep the configured values"
  }

  assert {
    condition     = tencentcloud_sqlserver_instance_tde.full.certificate_attribution == "kms" && tencentcloud_sqlserver_instance_tde.full.quote_uin == "100000000001"
    error_message = "certificate_attribution / quote_uin should keep the configured values"
  }

  assert {
    condition     = tencentcloud_sqlserver_instance_tde.full.cmk_id == "mock-cmk-id-0001" && tencentcloud_sqlserver_instance_tde.full.cmk_region == "ap-guangzhou"
    error_message = "computed cmk_id / cmk_region should resolve from mocked values"
  }

  assert {
    condition     = output.full_cmk_id == tencentcloud_sqlserver_instance_tde.full.cmk_id && output.full_cmk_region == tencentcloud_sqlserver_instance_tde.full.cmk_region
    error_message = "outputs should reference computed cmk_id / cmk_region"
  }
}

# Minimal configuration: only required fields, new optional params omitted
run "minimal_required_only_apply" {
  command = apply

  assert {
    condition     = tencentcloud_sqlserver_instance_tde.minimal.id == "mssql-mock-tde-0002"
    error_message = "minimal resource id should be the mocked instance id"
  }

  assert {
    condition     = tencentcloud_sqlserver_instance_tde.minimal.certificate_attribution == "self"
    error_message = "certificate_attribution should keep the configured value"
  }

  assert {
    condition     = tencentcloud_sqlserver_instance_tde.minimal.key_id == null || tencentcloud_sqlserver_instance_tde.minimal.key_id == "mock-kms-key-id-0001"
    error_message = "key_id is optional and must not be forced when omitted"
  }
}

# Plan-only: new fields present in configuration pass schema validation
run "plan_new_fields_present" {
  command = plan

  assert {
    condition     = tencentcloud_sqlserver_instance_tde.full.key_id == "mock-kms-key-id-0001"
    error_message = "plan should keep configured key_id"
  }

  assert {
    condition     = tencentcloud_sqlserver_instance_tde.full.key_region == "ap-guangzhou"
    error_message = "plan should keep configured key_region"
  }
}

# Plan-only: optional new fields omitted still plans successfully
run "plan_new_fields_omitted" {
  command = plan

  assert {
    condition     = tencentcloud_sqlserver_instance_tde.minimal.instance_id == "mssql-mock-tde-0002"
    error_message = "plan should accept minimal config without key_id / key_region"
  }
}

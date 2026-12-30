# Mock tests for tencentcloud_ssm_product_secret (SSM v20190923).
#
# This task adds the `delete_mode` argument (DeleteMode in DeleteSecret,
# Optional Int: 0 = delete credential only, 1 = delete credential and account).
#
# Schema validation happens during plan, which is the part with real
# verification power against the provider schema; apply runs use
# override_resource so no real cloud API is called.

override_resource {
  target = tencentcloud_ssm_product_secret.with_delete_mode
  values = {
    id          = "tf-ssm-product-secret-mock-1"
    secret_name = "tf-ssm-product-secret-mock-1"
    delete_mode = 1
  }
}

override_resource {
  target = tencentcloud_ssm_product_secret.without_delete_mode
  values = {
    id          = "tf-ssm-product-secret-mock-2"
    secret_name = "tf-ssm-product-secret-mock-2"
  }
}

run "plan_with_delete_mode" {
  command = plan

  assert {
    condition     = tencentcloud_ssm_product_secret.with_delete_mode.delete_mode == 1
    error_message = "delete_mode (Optional Int) should be accepted by the provider schema with the configured value 1"
  }

  assert {
    condition     = tencentcloud_ssm_product_secret.with_delete_mode.secret_name == "tf-ssm-product-secret-mock-1" && tencentcloud_ssm_product_secret.with_delete_mode.user_name_prefix == "tfmock" && tencentcloud_ssm_product_secret.with_delete_mode.product_name == "Mysql" && tencentcloud_ssm_product_secret.with_delete_mode.instance_id == "cdb-mock0001"
    error_message = "required arguments (secret_name / user_name_prefix / product_name / instance_id) should keep the configured values"
  }

  assert {
    condition     = length(tencentcloud_ssm_product_secret.with_delete_mode.domains) == 2 && length(tencentcloud_ssm_product_secret.with_delete_mode.privileges_list) == 2
    error_message = "domains set and privileges_list list should keep the configured elements"
  }

  assert {
    condition     = tencentcloud_ssm_product_secret.with_delete_mode.privileges_list[1].privilege_name == "DatabasePrivileges" && tencentcloud_ssm_product_secret.with_delete_mode.privileges_list[1].database == "mockdb"
    error_message = "nested privileges_list privilege_name / database should keep the configured values"
  }
}

run "plan_without_delete_mode" {
  command = plan

  assert {
    condition     = tencentcloud_ssm_product_secret.without_delete_mode.delete_mode == null
    error_message = "delete_mode is Optional and omitted, so its planned value should be null"
  }

  assert {
    condition     = tencentcloud_ssm_product_secret.without_delete_mode.description == "mock product secret without delete_mode" && tencentcloud_ssm_product_secret.without_delete_mode.kms_key_id == "kms-mock0001"
    error_message = "other Optional arguments (description / kms_key_id) should keep the configured values when delete_mode is omitted"
  }

  assert {
    condition     = length(tencentcloud_ssm_product_secret.without_delete_mode.domains) == 1 && length(tencentcloud_ssm_product_secret.without_delete_mode.tags) == 1
    error_message = "domains set and tags map should keep the configured elements"
  }
}

run "apply_with_delete_mode" {
  command = apply

  assert {
    condition     = tencentcloud_ssm_product_secret.with_delete_mode.id != "" && tencentcloud_ssm_product_secret.with_delete_mode.delete_mode == 1
    error_message = "resource id should be populated and delete_mode should resolve to the configured value"
  }

  assert {
    condition     = output.with_delete_mode_id == tencentcloud_ssm_product_secret.with_delete_mode.id && output.with_delete_mode_value == 1
    error_message = "outputs should resolve from the resource attributes (id / delete_mode)"
  }
}

run "apply_without_delete_mode" {
  command = apply

  assert {
    condition     = tencentcloud_ssm_product_secret.without_delete_mode.id != "" && tencentcloud_ssm_product_secret.without_delete_mode.delete_mode == null
    error_message = "resource id should be populated and an omitted Optional delete_mode should stay null"
  }

  assert {
    condition     = output.without_delete_mode_id == tencentcloud_ssm_product_secret.without_delete_mode.id
    error_message = "outputs should resolve from the resource id"
  }
}

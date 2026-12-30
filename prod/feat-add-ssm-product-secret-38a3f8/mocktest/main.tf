provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource blocks for tencentcloud_ssm_product_secret
# (CreateProductSecret / DescribeSecret / UpdateDescription / DeleteSecret,
#  ssm v20190923).
#
# This task adds the `delete_mode` argument (DeleteMode in DeleteSecret,
# Optional Int: 0 = delete credential only, 1 = delete credential and account).
#
# Required top-level arguments per the authoritative resource data:
#   secret_name (ForceNew), user_name_prefix, product_name, instance_id,
#   domains (set), privileges_list (list of {privilege_name, privileges, ...},
#   expressed as nested blocks)
# Optional top-level arguments: description, kms_key_id, tags,
#   rotation_begin_time, enable_rotation, rotation_frequency, status,
#   delete_mode
# Computed: create_time, secret_type, id (SecretName)
#
# Mock tests never reach the real cloud API.
# ==============================================================================

# Full configuration including the newly added delete_mode = 1.
resource "tencentcloud_ssm_product_secret" "with_delete_mode" {
  secret_name      = "tf-ssm-product-secret-mock-1"
  user_name_prefix = "tfmock"
  product_name     = "Mysql"
  instance_id      = "cdb-mock0001"
  description      = "mock product secret with delete_mode"
  delete_mode      = 1

  domains = ["%", "10.0.0.1"]

  privileges_list {
    privilege_name = "GlobalPrivileges"
    privileges     = ["SELECT", "INSERT"]
  }

  privileges_list {
    privilege_name = "DatabasePrivileges"
    privileges     = ["SELECT", "UPDATE"]
    database       = "mockdb"
  }
}

# delete_mode omitted (Optional): the argument being absent on the schema is
# the case that must still plan / apply cleanly (DeleteSecret called without
# DeleteMode).
resource "tencentcloud_ssm_product_secret" "without_delete_mode" {
  secret_name      = "tf-ssm-product-secret-mock-2"
  user_name_prefix = "tfmock"
  product_name     = "Mysql"
  instance_id      = "cdb-mock0002"
  description      = "mock product secret without delete_mode"
  kms_key_id       = "kms-mock0001"

  domains = ["%"]

  privileges_list {
    privilege_name = "GlobalPrivileges"
    privileges     = ["SELECT"]
  }

  tags = {
    env = "mock"
  }
}

output "with_delete_mode_id" {
  value = tencentcloud_ssm_product_secret.with_delete_mode.id
}

output "with_delete_mode_value" {
  value = tencentcloud_ssm_product_secret.with_delete_mode.delete_mode
}

output "without_delete_mode_id" {
  value = tencentcloud_ssm_product_secret.without_delete_mode.id
}

output "without_delete_mode_value" {
  value = tencentcloud_ssm_product_secret.without_delete_mode.delete_mode
}

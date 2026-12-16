provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  mock_instance_id = "mssql-mock-tde-0001"
}

# Full configuration: all authoritative fields including the new key_id / key_region params
resource "tencentcloud_sqlserver_instance_tde" "full" {
  instance_id             = local.mock_instance_id
  certificate_attribution = "kms"
  quote_uin               = "100000000001"
  key_id                  = "mock-kms-key-id-0001"
  key_region              = "ap-guangzhou"
}

# Minimal configuration: only required fields, new optional key_id / key_region omitted
resource "tencentcloud_sqlserver_instance_tde" "minimal" {
  instance_id             = "mssql-mock-tde-0002"
  certificate_attribution = "self"
}

output "full_cmk_id" {
  value = tencentcloud_sqlserver_instance_tde.full.cmk_id
}

output "full_cmk_region" {
  value = tencentcloud_sqlserver_instance_tde.full.cmk_region
}

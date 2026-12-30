provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Account-level CBS disk security configuration (config form B global
# singleton). Create/Update both call ModifyDiskSecurityConfigurations, Read
# calls DescribeDiskSecurityConfigurations, Delete calls
# DeleteDiskSecurityConfigurations.
resource "tencentcloud_cbs_disk_security_configuration" "full" {
  bind_auto_snapshot_policy = ["ap-guangzhou-3", "ap-guangzhou-4"]
  backup_delete_disk        = ["ap-shanghai-2"]
}

# Both configuration items are Optional+Computed; omitting them must still
# pass the provider schema validation at plan time.
resource "tencentcloud_cbs_disk_security_configuration" "minimal" {}

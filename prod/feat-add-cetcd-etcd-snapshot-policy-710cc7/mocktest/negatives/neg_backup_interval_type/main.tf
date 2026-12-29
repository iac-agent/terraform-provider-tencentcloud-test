provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Wrong type for backup_settings.backup_interval (int64): "abc" cannot be converted to a number
resource "tencentcloud_cetcd_etcd_snapshot_policy" "neg" {
  instance_id         = "etcd-mock0001"
  snapshot_policy_name = "tf-mock-policy"

  backup_settings = {
    backup_interval  = "abc"
    max_backup_count = 7
  }
}

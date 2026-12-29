provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing Required argument: instance_id
resource "tencentcloud_cetcd_etcd_snapshot_policy" "neg" {
  snapshot_policy_name = "tf-mock-policy"

  backup_settings = {
    backup_interval  = 86400
    max_backup_count = 7
  }
}

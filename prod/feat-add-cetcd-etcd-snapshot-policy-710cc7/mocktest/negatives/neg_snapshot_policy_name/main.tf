provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing Required argument: snapshot_policy_name
resource "tencentcloud_cetcd_etcd_snapshot_policy" "neg" {
  instance_id = "etcd-mock0001"

  backup_settings = {
    backup_interval  = 86400
    max_backup_count = 7
  }
}

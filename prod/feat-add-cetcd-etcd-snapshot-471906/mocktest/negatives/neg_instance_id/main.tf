provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing Required argument: instance_id
resource "tencentcloud_cetcd_etcd_snapshot" "neg" {
  snapshot_name = "tf-mock-snapshot"
}

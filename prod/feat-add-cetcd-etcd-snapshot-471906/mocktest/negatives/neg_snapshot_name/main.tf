provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing Required argument: snapshot_name
resource "tencentcloud_cetcd_etcd_snapshot" "neg" {
  instance_id = "etcd-mock0001"
}

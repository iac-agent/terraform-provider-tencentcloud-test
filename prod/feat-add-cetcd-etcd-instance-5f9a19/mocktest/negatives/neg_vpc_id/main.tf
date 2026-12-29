provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing Required argument: vpc_id
resource "tencentcloud_cetcd_etcd_instance" "neg" {
  name         = "tf-mock-etcd"
  etcd_version = "3.5.9"
}

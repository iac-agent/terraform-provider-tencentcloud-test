provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing Required argument: name
resource "tencentcloud_cetcd_etcd_instance" "neg" {
  vpc_id       = "vpc-mock0001"
  etcd_version = "3.5.9"
}

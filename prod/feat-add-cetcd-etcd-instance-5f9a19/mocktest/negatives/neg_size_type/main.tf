provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Wrong type for size (int64): "abc" cannot be converted to a number
resource "tencentcloud_cetcd_etcd_instance" "neg" {
  name         = "tf-mock-etcd"
  vpc_id       = "vpc-mock0001"
  etcd_version = "3.5.9"
  size         = "abc"
}

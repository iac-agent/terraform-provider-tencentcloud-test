provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

resource "tencentcloud_alb_load_balancer_bandwidth_package_attachment" "missing_load_balancer_id" {
  bandwidth_package_id = "bwp-mock0001"
}

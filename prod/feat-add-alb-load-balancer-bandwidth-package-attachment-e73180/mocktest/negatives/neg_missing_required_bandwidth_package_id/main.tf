provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

resource "tencentcloud_alb_load_balancer_bandwidth_package_attachment" "missing_bandwidth_package_id" {
  load_balancer_id = "alb-mock0001"
}

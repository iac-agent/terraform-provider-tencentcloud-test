provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative case: Required argument target_group_id omitted.
resource "tencentcloud_alb_target_group_target" "neg" {
  target_ip = "172.16.0.10"
  port      = 8080
}

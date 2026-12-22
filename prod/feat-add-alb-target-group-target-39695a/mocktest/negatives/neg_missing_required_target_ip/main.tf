provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative case: Required argument target_ip omitted.
resource "tencentcloud_alb_target_group_target" "neg" {
  target_group_id = "lbtg-mock001"
  port            = 8080
}

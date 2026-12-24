provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `vpc_id` is a Required argument of
# tencentcloud_alb_target_group (CreateTargetGroup.VpcId, Required in the
# authoritative data).
#
# A missing Required argument is a Terraform core configuration error that
# `expect_failures` cannot capture, so it is verified from the command line:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
resource "tencentcloud_alb_target_group" "neg_vpc_id" {
  target_type = "Instance"
  # vpc_id intentionally omitted.

  health_check_config = {
    health_check_enabled = false
  }
}

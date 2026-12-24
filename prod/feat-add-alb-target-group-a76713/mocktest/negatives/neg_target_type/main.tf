provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `target_type` is a Required argument of
# tencentcloud_alb_target_group (CreateTargetGroup.TargetType, Required in the
# authoritative data).
#
# A missing Required argument is a Terraform core configuration error that
# `expect_failures` cannot capture, so it is verified from the command line:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
resource "tencentcloud_alb_target_group" "neg_target_type" {
  # target_type intentionally omitted.
  vpc_id = "vpc-mock1234"

  health_check_config = {
    health_check_enabled = false
  }
}

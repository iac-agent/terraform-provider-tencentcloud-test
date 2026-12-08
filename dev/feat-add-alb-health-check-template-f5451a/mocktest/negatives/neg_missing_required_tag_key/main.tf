# Negative schema case: in the authoritative interface tree (Create.
# CreateHealthCheckTemplate) the nested tag object has two Required children,
# TagKey (tag_key) and TagValue (tag_value).
#
# Verified from the command line because a missing Required argument is a
# Terraform core configuration error that `expect_failures` cannot capture:
#
#   cd <caseDir>/negatives/neg_missing_required_tag_key \
#     && terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins \
#     && terraform validate
#
# Expected: non-zero exit code and an error containing
# "Missing required argument" (The argument "tag_key" is required).
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

resource "tencentcloud_alb_health_check_template" "neg_tag_key" {
  health_check_template_name       = "tf-mock-hct-neg"
  health_check_protocol            = "HTTP"
  health_check_port                = 80
  health_check_healthy_threshold   = 2
  health_check_unhealthy_threshold = 2

  tags = [
    {
      # tag_key intentionally omitted (Required in the authoritative data).
      tag_value = "mock"
    },
  ]
}

provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `policy_id` is a Required argument of
# tencentcloud_organization_list_targets_for_policy
# (ListTargetsForPolicy.PolicyId, Required in the authoritative data).
#
# A missing Required argument is a Terraform core configuration error that
# `expect_failures` cannot capture, so it is verified from the command line:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
data "tencentcloud_organization_list_targets_for_policy" "neg_policy_id" {
  # policy_id intentionally omitted.
  target_type = "All"
}

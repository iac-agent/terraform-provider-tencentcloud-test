provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative case: Required argument `target_id` is missing. Must be rejected
# by Terraform with "Missing required argument".
data "tencentcloud_organization_list_policies_for_target" "neg_target_id" {
  policy_type = "SERVICE_CONTROL_POLICY"
}

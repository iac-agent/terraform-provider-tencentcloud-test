provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `policy_id` is a Required int argument of
# tencentcloud_organization_list_targets_for_policy
# (ListTargetsForPolicy.PolicyId, int, Required in the authoritative data).
# A non-numeric string is not convertible to number, so the provider schema
# must reject the configuration at validate time.
# Expected: non-zero exit and an error mentioning a number is required.
data "tencentcloud_organization_list_targets_for_policy" "neg_bad_policy_id_type" {
  policy_id = "abc"
}

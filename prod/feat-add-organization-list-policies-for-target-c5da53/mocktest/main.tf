provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Minimal query: only the required target_id is set, policy_type and keyword
# are omitted (Optional attributes must be accepted when absent).
data "tencentcloud_organization_list_policies_for_target" "minimal" {
  target_id = 10083
}

# Query with all filters set.
data "tencentcloud_organization_list_policies_for_target" "filtered" {
  target_id   = 10083
  policy_type = "SERVICE_CONTROL_POLICY"
  keyword     = "tf-example"
}

# Query tag policies for a node target.
data "tencentcloud_organization_list_policies_for_target" "tag_policy" {
  target_id   = 20001
  policy_type = "TAG_POLICY"
}

output "minimal_id" {
  value = data.tencentcloud_organization_list_policies_for_target.minimal.id
}

output "filtered_target_id" {
  value = data.tencentcloud_organization_list_policies_for_target.filtered.target_id
}

output "tag_policy_type" {
  value = data.tencentcloud_organization_list_policies_for_target.tag_policy.policy_type
}

provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_organization_list_targets_for_policy queries the list of
# targets associated with a specified policy (ListTargetsForPolicy,
# organization v20210331).
#
# Authoritative shape (IACP interface tree + provider schema):
#   Required: policy_id (PolicyId, int)
#   Optional: target_type (TargetType, string), policy_type (PolicyType,
#             string), keyword (Keyword, string)
#   Computed: id (random token from fwHelper.BuildToken()),
#             list (List of objects: uin int, related_type int, name string,
#             add_time string)
#
# Mock tests never reach the real cloud API.

# Full query: every documented Optional argument is set.
data "tencentcloud_organization_list_targets_for_policy" "full" {
  policy_id   = var.policy_id
  target_type = "All"
  policy_type = "SERVICE_CONTROL_POLICY"
  keyword     = "12345 12346"
}

# Minimal query: only the Required argument policy_id is set.
data "tencentcloud_organization_list_targets_for_policy" "minimal" {
  policy_id = 12346
}

output "full_id" {
  value = data.tencentcloud_organization_list_targets_for_policy.full.id
}

output "minimal_id" {
  value = data.tencentcloud_organization_list_targets_for_policy.minimal.id
}

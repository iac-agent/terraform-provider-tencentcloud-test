provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online tests for the tencentcloud_organization_policies data source
# (ListPolicies, organization v20210331).
#
# ListPolicies is a pure read-only list query, so nothing is created or
# destroyed here: `terraform test` leaves no cloud-side residue.
# All request arguments (scope / keyword / policy_type) are Optional.

# Query with no filters: cloud defaults apply (scope=All, policy_type=SERVICE_CONTROL_POLICY).
data "tencentcloud_organization_policies" "all" {}

# Second independent read of the same unfiltered query, used by the stability case.
data "tencentcloud_organization_policies" "all_again" {}

# Filter by scope: only preset policies.
data "tencentcloud_organization_policies" "preset" {
  scope = var.scope_preset
}

# Filter by scope: only custom policies.
data "tencentcloud_organization_policies" "custom" {
  scope = var.scope_custom
}

# Filter by policy_type: tag policies.
data "tencentcloud_organization_policies" "tag_policy" {
  policy_type = var.policy_type_tag
  scope       = var.scope_all
}

# Filter by keyword: a unique placeholder that matches no policy name.
data "tencentcloud_organization_policies" "keyword_no_match" {
  keyword = var.keyword_no_match
  scope   = var.scope_all
}

output "all_policies_id" {
  value = data.tencentcloud_organization_policies.all.id
}

output "all_policies_list" {
  value = data.tencentcloud_organization_policies.all.list
}

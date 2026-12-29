provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Query the Organization policy list (ListPolicies, organization v20210331).
# All request arguments (scope / keyword / policy_type) are Optional.

data "tencentcloud_organization_policies" "minimal" {}

data "tencentcloud_organization_policies" "full" {
  keyword     = "tf-example-policy"
  policy_type = "SERVICE_CONTROL_POLICY"
  scope       = "All"
}

output "minimal_policies_id" {
  value = data.tencentcloud_organization_policies.minimal.id
}

output "full_policies_id" {
  value = data.tencentcloud_organization_policies.full.id
}

output "full_policies_list" {
  value = data.tencentcloud_organization_policies.full.list
}

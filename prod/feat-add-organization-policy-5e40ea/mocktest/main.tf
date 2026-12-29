provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_organization_policy (organization v20210331):
#   Create: CreatePolicy      Read: DescribePolicy
#   Update: UpdatePolicy      Delete: DeletePolicy
#
# Authoritative attribute shape (IACP interface tree + provider schema):
#   name        string Required   (CreatePolicy.Name)
#   content     string Required   (CreatePolicy.Content)
#   type        string Required   (CreatePolicy.Type: SERVICE_CONTROL_POLICY | TAG_POLICY)
#   description string Optional+Computed (CreatePolicy.Description)
#   id          string Computed   (CreatePolicy response PolicyId)
#
# Mock tests never reach the real cloud API.

# Full configuration: every Required argument plus the Optional description.
resource "tencentcloud_organization_policy" "full" {
  name        = var.name
  content     = var.content
  type        = var.policy_type
  description = var.description
}

# Minimal configuration: only the Required arguments are set; the
# Optional+Computed description is omitted and filled from the mocked
# read-back.
resource "tencentcloud_organization_policy" "minimal" {
  name    = "tf-mock-policy-minimal"
  content = "{\"version\":\"2.0\",\"statement\":[]}"
  type    = "TAG_POLICY"
}

output "policy_ids" {
  description = "Policy ids of the mocked organization policies."
  value = [
    tencentcloud_organization_policy.full.id,
    tencentcloud_organization_policy.minimal.id,
  ]
}

output "policy_id_by_name" {
  description = "Lookup name -> id over the mocked policies."
  value = {
    for p in [tencentcloud_organization_policy.full, tencentcloud_organization_policy.minimal] : p.name => p.id
  }
}

output "full_policy" {
  description = "Configuration-side attributes of the 'full' policy as seen in state."
  value = {
    name        = tencentcloud_organization_policy.full.name
    content     = tencentcloud_organization_policy.full.content
    type        = tencentcloud_organization_policy.full.type
    description = tencentcloud_organization_policy.full.description
  }
}

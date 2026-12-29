provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online tests for the tencentcloud_organization_policy resource
# (organization v20210331, terraform-plugin-framework resource):
#   Create -> CreatePolicy
#   Read   -> DescribePolicy
#   Update -> UpdatePolicy (in place: name / content / type / description are
#             all updatable, no ForceNew attribute in the schema)
#   Delete -> DeletePolicy
#
# Schema attributes exercised below:
#   name        string Required (CreatePolicy.Name)
#   content     string Required (CreatePolicy.Content, CAM policy syntax)
#   type        string Required (CreatePolicy.Type: SERVICE_CONTROL_POLICY |
#               TAG_POLICY)
#   description string Optional+Computed (CreatePolicy.Description)
#   id          string Computed (CreatePolicy response PolicyId, numeric string)
#
# The policy is created and destroyed entirely by this test (DeletePolicy via
# `terraform test` at the end of the run); no existing resource is referenced
# or modified. Managing organization policies requires the execution
# credentials to belong to the organization management account.
# ==============================================================================

resource "tencentcloud_organization_policy" "example" {
  name        = var.policy_name
  content     = var.policy_content
  type        = var.policy_type
  description = var.policy_description
}

output "policy_id" {
  description = "Numeric cloud-side policy id (PolicyId) of the created organization policy."
  value       = tencentcloud_organization_policy.example.id
}

output "policy_attributes" {
  description = "Configuration-side attributes of the organization policy as seen in state."
  value = {
    name        = tencentcloud_organization_policy.example.name
    content     = tencentcloud_organization_policy.example.content
    type        = tencentcloud_organization_policy.example.type
    description = tencentcloud_organization_policy.example.description
  }
}

provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_organization_attach_policy (organization v20210331):
#   Create: AttachPolicy   Read: ListTargetsForPolicy   Delete: DetachPolicy
#
# Authoritative attribute shape (IACP interface tree + provider schema):
#   policy_id   int    Required (AttachPolicy.PolicyId)
#   target_type string Required (AttachPolicy.TargetType: NODE | MEMBER)
#   target_id   int    Required (AttachPolicy.TargetId)
#   type        string Optional (AttachPolicy.Type: SERVICE_CONTROL_POLICY | TAG_POLICY)
#   id          string Computed (composite id policy_id#target_type#target_id)
#
# Mock tests never reach the real cloud API.

# Full configuration: every Required argument plus the Optional `type`.
resource "tencentcloud_organization_attach_policy" "full" {
  policy_id   = 3000001
  target_type = "MEMBER"
  target_id   = 100000000001
  type        = "SERVICE_CONTROL_POLICY"
}

# Minimal configuration: only the Required arguments are set; the Optional
# `type` is omitted.
resource "tencentcloud_organization_attach_policy" "minimal" {
  policy_id   = 3000002
  target_type = "NODE"
  target_id   = var.target_id
}

output "full_attach_id" {
  description = "Composite id of the full mocked attachment."
  value       = tencentcloud_organization_attach_policy.full.id
}

output "minimal_attach_id" {
  description = "Composite id of the minimal mocked attachment."
  value       = tencentcloud_organization_attach_policy.minimal.id
}

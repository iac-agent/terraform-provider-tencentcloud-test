provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource blocks for tencentcloud_organization_enable_policy_type
# (DescribePolicyConfig / EnablePolicyType / DisablePolicyType, organization
#  v20210331) — config kind, switch-style toggle on an organization.
#
# Schema per the authoritative resource data:
#   organization_id  int     Required, RequiresReplace (OrganizationId)
#   policy_type      string  Required, RequiresReplace (PolicyType:
#                            SERVICE_CONTROL_POLICY | TAG_POLICY)
#   id               string  Computed (<organization_id>#<policy_type>)
#   status           int     Computed (DescribePolicyConfig Status: 0|1)
#   type             string  Computed (DescribePolicyConfig Type:
#                            SERVICE_CONTROL_POLICY | TAG_POLICY)
# Mock tests never reach the real cloud API.
# ==============================================================================

# Minimal configuration: service control policy enabled on an organization.
resource "tencentcloud_organization_enable_policy_type" "scp" {
  organization_id = 12345
  policy_type     = "SERVICE_CONTROL_POLICY"
}

# Tag policy enabled on an organization.
resource "tencentcloud_organization_enable_policy_type" "tag" {
  organization_id = 12345
  policy_type     = "TAG_POLICY"
}

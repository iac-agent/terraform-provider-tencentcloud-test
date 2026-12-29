provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online tests for the tencentcloud_organization_list_policies_for_target data
# source (ListPoliciesForTarget, organization v20210331, framework data source).
#
# The data source is a pure read query: it lists the policies attached to one
# organization target (node ID or member account UIN) and writes them into
# `list`. It creates nothing on the cloud, so every run block leaves no residue
# and needs no destroy. `id` is a random token generated at read time
# (fwHelper.BuildToken()); paging (Rp/Page) is handled inside the provider
# service loop and TotalNum is intentionally not exposed.
#
# The only pre-existing cloud object referenced is the organization target
# given by var.target_id (dependency field target_id, injected as
# TF_VAR_target_id from the '01 execution prerequisites' dependency area); when
# it is not filled in, the OwnerUIN of the execution credentials is used (the
# management account UIN always belongs to the executing account's organization).
# The target is only queried, never modified or deleted.
#
# Schema inputs exercised below:
#   target_id (Required), policy_type (Optional: SERVICE_CONTROL_POLICY /
#   TAG_POLICY), keyword (Optional, fuzzy match on policy name).
# Schema outputs asserted:
#   id (random token), target_id / policy_type / keyword echoed, `list` nested
#   items (strategy_id, strategy_name, remark, uin, type, add_time,
#   update_time, name, attach_time).
# ==============================================================================

data "tencentcloud_user_info" "this" {}

locals {
  # Dependency target: explicit node ID / member UIN, or the OwnerUIN of the
  # execution credentials.
  target_id = var.target_id != "" ? tonumber(trimspace(var.target_id)) : tonumber(data.tencentcloud_user_info.this.owner_uin)
}

# Case 1 - minimal query: only the Required target_id is set, policy_type and
# keyword are omitted (Optional attributes must be accepted when absent).
data "tencentcloud_organization_list_policies_for_target" "minimal" {
  target_id = local.target_id

  lifecycle {
    precondition {
      condition     = local.target_id != null && local.target_id > 0
      error_message = "target_id must resolve to a positive organization node ID or member account UIN (provide dependency field target_id or valid credentials)."
    }
  }
}

# Case 2 - explicit SERVICE_CONTROL_POLICY (the API default policy type).
data "tencentcloud_organization_list_policies_for_target" "scp" {
  target_id   = local.target_id
  policy_type = var.policy_type_scp
}

# Case 3 - TAG_POLICY policy type.
data "tencentcloud_organization_list_policies_for_target" "tag_policy" {
  target_id   = local.target_id
  policy_type = var.policy_type_tag
}

# Case 4 - keyword filter driven by real cloud data: sample the name of the
# first policy returned by the unfiltered query; when the target has no policy
# attached, fall back to a placeholder keyword (an empty result is valid).
locals {
  unfiltered_list = data.tencentcloud_organization_list_policies_for_target.minimal.list
  has_sample      = length(local.unfiltered_list) > 0 && try(local.unfiltered_list[0].strategy_name, null) != null && try(local.unfiltered_list[0].strategy_name, "") != ""
  sample_keyword  = local.has_sample ? local.unfiltered_list[0].strategy_name : var.fallback_keyword
}

data "tencentcloud_organization_list_policies_for_target" "by_keyword" {
  target_id = local.target_id
  keyword   = local.sample_keyword
}

output "minimal_id" {
  value = data.tencentcloud_organization_list_policies_for_target.minimal.id
}

output "minimal_target_id" {
  value = data.tencentcloud_organization_list_policies_for_target.minimal.target_id
}

output "minimal_list_size" {
  value = length(data.tencentcloud_organization_list_policies_for_target.minimal.list)
}

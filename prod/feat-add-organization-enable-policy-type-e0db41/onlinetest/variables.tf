# Online tests of the tencentcloud_organization_enable_policy_type resource
# (DescribePolicyConfig + EnablePolicyType, organization v20210331,
# framework config subtype).
#
# Execution-time inputs:
#   - secret_id / secret_key: injected credentials (never committed).
#   - organization_id: dependency resource id (existing Tencent Cloud
#     Organization id, DescribeOrganization OrgId) filled in the
#     "01 执行前置" dependency panel and injected as TF_VAR_organization_id.
# Every other variable carries a usable default so the module needs no manual
# business-parameter input.

variable "region" {
  description = "Tencent Cloud region for the online tests (e.g. ap-guangzhou). Organization is a global product; ap-guangzhou is a safe default."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (injected at execution time; never committed)."
  type        = string
  default     = null
  sensitive   = true
}

variable "secret_key" {
  description = "Tencent Cloud secret key (injected at execution time; never committed)."
  type        = string
  default     = null
  sensitive   = true
}

# ---------------------------------------------------------------------------
# Dependency resource id (page 「01 执行前置」, injected as __dep__organization_id).
# Empty => the precondition in main.tf fails fast at plan time; the test never
# creates or deletes an organization (organization lifecycle affects the whole
# account and is out of scope for this policy-type switch test).
# ---------------------------------------------------------------------------

variable "organization_id" {
  description = "ID of an existing Tencent Cloud Organization (DescribeOrganization OrgId, numeric, e.g. 100000000001) whose policy type enablement is managed. Leave empty unless injected from the dependency panel."
  type        = string
  default     = ""

  validation {
    condition     = trimspace(var.organization_id) == "" || can(regex("^[0-9]+$", trimspace(var.organization_id)))
    error_message = "organization_id must be a numeric Tencent Cloud Organization id when provided, or be left empty."
  }
}

# ---------------------------------------------------------------------------
# Business parameters (usable defaults, no manual input needed).
# ---------------------------------------------------------------------------

variable "policy_type_scp" {
  description = "Policy type used by the create run block: SERVICE_CONTROL_POLICY (service control policy)."
  type        = string
  default     = "SERVICE_CONTROL_POLICY"

  validation {
    condition     = contains(["SERVICE_CONTROL_POLICY", "TAG_POLICY"], var.policy_type_scp)
    error_message = "policy_type_scp must be SERVICE_CONTROL_POLICY or TAG_POLICY."
  }
}

variable "policy_type_tag" {
  description = "Policy type used by the replacement run block: TAG_POLICY (tag policy)."
  type        = string
  default     = "TAG_POLICY"

  validation {
    condition     = contains(["SERVICE_CONTROL_POLICY", "TAG_POLICY"], var.policy_type_tag)
    error_message = "policy_type_tag must be SERVICE_CONTROL_POLICY or TAG_POLICY."
  }
}

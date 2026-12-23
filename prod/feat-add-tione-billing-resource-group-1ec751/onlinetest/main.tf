provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online tests for the tencentcloud_tione_billing_resource_group data source
# (DescribeBillingResourceGroup, TI-ONE v2021-11-11, framework data source).
#
# The data source is read-only: it queries the nodes of one TI-ONE billing
# resource group and creates nothing on the cloud, so every run block leaves
# no residue and needs no destroy. `id` is a random token generated at read
# time (fwHelper.BuildToken()). Offset / Limit paging is handled inside the
# provider service loop and TotalCount is intentionally not exposed.
#
# The only pre-existing cloud object referenced is the billing resource group
# given by var.resource_group_id (dependency field resource_group_id, injected
# as TF_VAR_resource_group_id from the '01 execution prerequisites' dependency
# area). The group is only queried, never modified or deleted.
#
# Schema inputs exercised below:
#   resource_group_id (Required), order / order_field (ASC|DESC, CreateTime|ExpireTime),
#   filters[].name / values / negative / fuzzy (documented filter names:
#   InstanceId, InstanceStatus).
# Schema outputs asserted:
#   id (random token), resource_group_sw_type, instance_set[] (nested node
#   objects incl. used_resource / total_resource / available_resource).
#
# Filter values are sampled from the real unfiltered result (locals below) so
# the filtered queries are driven by real cloud data; when the group has no
# node yet, placeholders are used and the value-dependent asserts degrade to
# empty-result checks (an empty list is a valid response, not a failure).
# ==============================================================================

# Case 1 - minimal query: only the Required resource_group_id is set, every
# Optional argument (ti_project_id / order / order_field / filters) is omitted.
data "tencentcloud_tione_billing_resource_group" "minimal" {
  resource_group_id = var.resource_group_id

  lifecycle {
    precondition {
      condition     = length(trimspace(var.resource_group_id)) > 0
      error_message = "resource_group_id must be provided (dependency field resource_group_id) with the ID of an existing TI-ONE billing resource group owned by the execution credentials."
    }
  }
}

# Case 2 - sorting: ascending order on the node creation time.
data "tencentcloud_tione_billing_resource_group" "sorted" {
  resource_group_id = var.resource_group_id
  order             = var.order
  order_field       = var.order_field
}

locals {
  all_instances = data.tencentcloud_tione_billing_resource_group.minimal.instance_set

  # Representative values sampled from the real (unfiltered) result so the
  # filtered queries below are driven by real cloud data instead of any
  # hard-coded parameter value.
  sample_instance_id = try([for n in local.all_instances : n.instance_id if n.instance_id != null && n.instance_id != ""][0], "")
  sample_status = try(
    [for n in local.all_instances : n.instance_status if n.instance_status != null && n.instance_status != ""][0],
    var.status_filter
  )

  has_nodes          = length(local.all_instances) > 0
  has_sample_instance = local.sample_instance_id != ""

  filter_instance_id = local.has_sample_instance ? local.sample_instance_id : var.nonexist_instance_id
}

# Case 3 - exact-match filter on a real node id (fuzzy off, negative off).
data "tencentcloud_tione_billing_resource_group" "by_instance_id" {
  resource_group_id = var.resource_group_id

  filters = [
    {
      name     = "InstanceId"
      values   = [local.filter_instance_id]
      negative = false
      fuzzy    = false
    },
  ]
}

# Case 4 - filter on the sampled real node status.
data "tencentcloud_tione_billing_resource_group" "by_status" {
  resource_group_id = var.resource_group_id

  filters = [
    {
      name     = "InstanceStatus"
      values   = [local.sample_status]
      negative = false
      fuzzy    = false
    },
  ]
}

# Case 5 - fuzzy match combined with the negative flag on the sampled node
# id: the inverted view must not contain the matched node itself.
data "tencentcloud_tione_billing_resource_group" "fuzzy_negative" {
  resource_group_id = var.resource_group_id

  filters = [
    {
      name     = "InstanceId"
      values   = [local.filter_instance_id]
      negative = true
      fuzzy    = true
    },
  ]
}

output "minimal_id" {
  description = "Random token id of the minimal query."
  value       = data.tencentcloud_tione_billing_resource_group.minimal.id
}

output "instance_count" {
  description = "Number of nodes returned by the minimal query."
  value       = length(local.all_instances)
}

provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Minimal query: only the Required resource_group_id is set; every other
# argument (ti_project_id, order, order_field, filters) is Optional and
# omitted, which the provider schema must accept.
data "tencentcloud_tione_billing_resource_group" "minimal" {
  resource_group_id = "rg-mock-0001"
}

# Full query: every exposed query input — workspace id, sort order/field and a
# filter (name/values/negative/fuzzy, mirroring the Filter nested object).
data "tencentcloud_tione_billing_resource_group" "filtered" {
  resource_group_id = "rg-mock-0002"
  ti_project_id     = "0"
  order             = "ASC"
  order_field       = "ExpireTime"

  filters = [
    {
      name     = "InstanceId"
      values   = ["instance-mock-0001", "instance-mock-0002"]
      negative = false
      fuzzy    = true
    },
  ]
}

# Derived value over the computed instance_set list, verifying that references
# to the nested attributes resolve.
output "instance_ids" {
  description = "Ids of the nodes returned by the filtered query."
  value       = [for item in data.tencentcloud_tione_billing_resource_group.filtered.instance_set : item.instance_id]
}

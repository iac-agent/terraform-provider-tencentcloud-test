provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Minimal query: every argument of tencentcloud_tione_notebooks is Optional,
# so an empty block must be accepted by the provider schema.
data "tencentcloud_tione_notebooks" "minimal" {}

# Full query covering every exposed query input: workspace, sort options,
# filters (name/values/negative/fuzzy) and tag_filters (tag_key/tag_values).
data "tencentcloud_tione_notebooks" "filtered" {
  ti_project_id = "0"
  order         = "DESC"
  order_field   = "UpdateTime"

  filters = [
    {
      name     = "Status"
      values   = ["Running"]
      negative = false
      fuzzy    = true
    },
  ]

  tag_filters = [
    {
      tag_key    = "env"
      tag_values = ["tf-test"]
    },
  ]
}

# Derived values over the computed notebook_set list, verifying that references
# to the nested attributes resolve.
output "notebook_ids" {
  description = "Notebook ids returned by the filtered query."
  value       = [for nb in data.tencentcloud_tione_notebooks.filtered.notebook_set : nb.id]
}

output "notebook_resource_cpus" {
  description = "CPU of each notebook resource configuration."
  value       = [for nb in data.tencentcloud_tione_notebooks.filtered.notebook_set : nb.resource_conf.cpu]
}

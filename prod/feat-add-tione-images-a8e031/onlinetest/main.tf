provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full preset image list of the default TI workspace: DescribePresetImageList
# is called with no filter and no sort. The data source is read-only — it
# creates nothing on the cloud, so `terraform test` leaves no residue.
data "tencentcloud_tione_images" "all" {}

# Filtered and sorted view: only images applicable to the given module
# (documented ApplicableModule filter, e.g. Notebook), sorted by ImageRepo
# descending. The filter inputs are echoed into state unchanged and the cloud
# must return a consistent filtered view.
data "tencentcloud_tione_images" "module_filtered" {
  filters = [
    {
      name     = "ApplicableModule"
      values   = [var.filter_applicable_module]
      negative = false
      fuzzy    = false
    },
  ]

  order_field = ["ImageRepo"]
  order       = ["Desc"]
}

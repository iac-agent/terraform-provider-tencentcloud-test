provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Query the TI-ONE preset image list (DescribePresetImageList, tione v20211111).
# All request parameters (ti_project_id / filters / order_field / order) are
# Optional, so a data block with no arguments is a valid query.

data "tencentcloud_tione_images" "all" {}

data "tencentcloud_tione_images" "filtered" {
  ti_project_id = "tf-test-ti-project"

  filters = [
    {
      name     = "Framework"
      values   = ["Pytorch"]
      negative = false
      fuzzy    = false
    }
  ]

  order_field = ["CreateTime"]
  order        = ["Desc"]
}

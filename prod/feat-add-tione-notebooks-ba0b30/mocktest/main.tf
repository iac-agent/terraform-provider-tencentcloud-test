provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Query the TI-ONE notebook list (DescribeNotebooks, tione v20211111).
# All request parameters (ti_project_id / order / order_field / filters /
# tag_filters) are Optional, so a data block with no arguments is valid.

data "tencentcloud_tione_notebooks" "all" {}

data "tencentcloud_tione_notebooks" "filtered" {
  ti_project_id = "tf-test-ti-project"
  order         = "ASC"
  order_field   = "CreateTime"

  filters = [
    {
      name     = "Status"
      values   = ["Running"]
      negative = false
      fuzzy    = false
    }
  ]

  tag_filters = [
    {
      tag_key    = "env"
      tag_values = ["test"]
    }
  ]
}

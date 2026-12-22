provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Read-only online test for `tencentcloud_tione_events` (DescribeEvents,
# tione v20211111). The data source only reads events from the cloud and
# creates nothing, so `terraform test` leaves no residue.
data "tencentcloud_tione_events" "this" {
  service       = var.service
  ti_project_id = var.ti_project_id
  service_id    = var.service_id
  start_time    = var.start_time
  end_time      = var.end_time
  order         = var.order
  order_field   = var.order_field

  filters = var.filter_name == null ? null : [
    {
      name     = var.filter_name
      values   = [var.filter_value]
      negative = false
      fuzzy    = false
    },
  ]
}

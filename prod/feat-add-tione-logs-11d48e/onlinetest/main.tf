provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Read-only online test for `tencentcloud_tione_logs` (DescribeLogs,
# tione v20211111). The data source only reads logs from the cloud and creates
# nothing, so `terraform test` leaves no residue.
data "tencentcloud_tione_logs" "this" {
  service       = var.service
  ti_project_id = var.ti_project_id
  start_time    = var.start_time
  end_time      = var.end_time
  service_id    = var.service_id
  pod_name      = var.pod_name
  order         = var.order
  order_field   = var.order_field
  log_stream    = var.log_stream

  filters = var.filter_keyword == null ? null : [
    {
      name     = "Key"
      values   = [var.filter_keyword]
      negative = false
      fuzzy    = false
    },
  ]
}

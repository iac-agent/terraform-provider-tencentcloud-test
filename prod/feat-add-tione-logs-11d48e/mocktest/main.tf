provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Query TI-ONE logs (DescribeLogs, tione v20211111).
# Only `service` is Required; every other query parameter is Optional.

data "tencentcloud_tione_logs" "minimal" {
  service = "TRAIN"
}

data "tencentcloud_tione_logs" "full" {
  service       = "NOTEBOOK"
  ti_project_id = "ti-mock-project-0001"
  start_time    = "2024-11-14T16:00:00+08:00"
  end_time      = "2024-11-14T17:00:00+08:00"
  service_id    = "nb-mock-123456789"
  pod_name      = "nb-pod-0*"
  order         = "DESC"
  order_field   = "Timestamp"
  log_stream    = "stdout"

  filters = [
    {
      name     = "Key"
      values   = ["error"]
      negative = false
      fuzzy    = false
    }
  ]
}

output "full_logs_id" {
  value = data.tencentcloud_tione_logs.full.id
}

output "full_logs_content_count" {
  value = length(data.tencentcloud_tione_logs.full.content)
}

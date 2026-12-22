provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Query TI-ONE events (DescribeEvents, tione v20211111).
# Only `service` is Required; every other query parameter is Optional.

data "tencentcloud_tione_events" "minimal" {
  service = "TRAIN"
}

data "tencentcloud_tione_events" "full" {
  service       = "NOTEBOOK"
  ti_project_id = "ti-mock-project-0001"
  service_id    = "nb-mock-pod-12345"
  start_time    = "2024-11-14T16:00:00+08:00"
  end_time      = "2024-11-14T17:00:00+08:00"
  order         = "DESC"
  order_field   = "LastTimestamp"

  filters = [
    {
      name     = "Type"
      values   = ["Warning"]
      negative = false
      fuzzy    = false
    }
  ]
}

output "full_events_id" {
  value = data.tencentcloud_tione_events.full.id
}

output "full_events_count" {
  value = length(data.tencentcloud_tione_events.full.events)
}

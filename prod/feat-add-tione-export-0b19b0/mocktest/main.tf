provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full configuration: every documented Optional argument of
# tencentcloud_tione_export is set alongside the Required `service` argument.
# Create calls CreateExport (async, polled via DescribeExport), read calls
# DescribeExport and destroy calls DeleteExport (async, polled via
# DescribeExport). Mock tests never reach the real cloud API.
resource "tencentcloud_tione_export" "full" {
  service       = "TRAIN"
  ti_project_id = "project-mock0001"
  service_id    = "train-mock0001-1"
  start_time    = "2024-01-01T00:00:00+08:00"
  end_time      = "2024-01-01T01:00:00+08:00"
  format        = "csv"
  pod_name      = "train-mock0001-1-0"
  job_category  = "FullManagedJob"
  instance_type = "INFER"
  instance_id   = "ms-mock0001-1"
  type          = "USER"

  timeouts {
    create = "15m"
    delete = "15m"
  }
}

# Minimal configuration: only the Required `service` argument; all Optional
# arguments (including the timeouts block) omitted.
resource "tencentcloud_tione_export" "minimal" {
  service = "NOTEBOOK"
}

# Derived values: verifies the computed identity attribute and configured
# arguments are referenceable from outputs.
output "full_id" {
  value = tencentcloud_tione_export.full.id
}

output "minimal_id" {
  value = tencentcloud_tione_export.minimal.id
}

output "full_service_and_format" {
  value = "${tencentcloud_tione_export.full.service}/${tencentcloud_tione_export.full.format}"
}

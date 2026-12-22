provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for `tencentcloud_tione_export` (tione v20211111):
#   Create -> CreateExport (async, polled via DescribeExport)
#   Read   -> DescribeExport
#   Delete -> DeleteExport (async, polled via DescribeExport)
#
# The export task is a transient cloud-side log download task created and
# deleted by this configuration. Nothing pre-existing is referenced, and
# `terraform test` destroys the resource at the end of the run, so no residue
# is left behind.

# Case 1: full configuration — every documented Optional argument is set
# alongside the Required `service` argument.
resource "tencentcloud_tione_export" "full" {
  service       = var.service
  ti_project_id = var.ti_project_id
  service_id    = var.service_id
  start_time    = var.start_time
  end_time      = var.end_time
  format        = var.format
  pod_name      = var.pod_name
  job_category  = var.job_category
  instance_type = var.instance_type
  instance_id   = var.instance_id
  type          = var.type

  timeouts {
    create = "15m"
    delete = "15m"
  }
}

# Case 2: minimal configuration — only the Required `service` argument; all
# Optional arguments (including the timeouts block) are omitted.
resource "tencentcloud_tione_export" "minimal" {
  service = var.service
}

output "full_id" {
  value = tencentcloud_tione_export.full.id
}

output "minimal_id" {
  value = tencentcloud_tione_export.minimal.id
}

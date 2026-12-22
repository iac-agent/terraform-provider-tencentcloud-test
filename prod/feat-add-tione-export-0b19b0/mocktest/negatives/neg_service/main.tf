provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `service` is the Required argument of
# tencentcloud_tione_export (CreateExport.Service, Required in the
# authoritative data).
#
# A missing Required argument is a Terraform core configuration error that
# `expect_failures` cannot capture, so it is verified from the command line:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
resource "tencentcloud_tione_export" "neg_service" {
  # service intentionally omitted.
  ti_project_id = "project-mock0001"
  service_id    = "train-mock0001-1"
}

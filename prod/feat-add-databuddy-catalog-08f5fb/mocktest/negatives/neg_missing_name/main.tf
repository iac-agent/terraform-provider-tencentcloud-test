provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `name` is a Required argument of
# tencentcloud_databuddy_catalog (CreateCatalog.Name, Required in the
# authoritative data).
#
# A missing Required argument is a Terraform core configuration error that
# `expect_failures` cannot capture, so it is verified from the command line:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
resource "tencentcloud_databuddy_catalog" "neg_name" {
  # name intentionally omitted.
  workspace_id = "ws-neg-0001"
  type         = "TABLE"
}

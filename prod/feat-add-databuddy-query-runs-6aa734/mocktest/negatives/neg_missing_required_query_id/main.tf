provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `query_id` is a Required argument of
# tencentcloud_databuddy_query_runs (ListQueryRuns.QueryId, Required in the
# authoritative data).
#
# A missing Required argument is a Terraform core configuration error that
# `expect_failures` cannot capture, so it is verified from the command line:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
data "tencentcloud_databuddy_query_runs" "neg_query_id" {
  # query_id intentionally omitted.
  workspace_id = "17697410068842890"
}

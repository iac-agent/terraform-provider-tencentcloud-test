# Negative schema case: DescribeZones has no Request parameter, so the data
# source exposes no query/filter input at all. An argument that does not exist
# in the authoritative schema (here a paging knob `limit`, which the provider
# deliberately does not expose either) must be rejected.
#
# Verified from the command line because Terraform-core configuration errors
# cannot be captured by `expect_failures`:
#
#   cd <caseDir>/negatives/neg_unsupported_argument \
#     && terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins \
#     && terraform validate
#
# Expected: non-zero exit code and an error containing "Unsupported argument".
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

data "tencentcloud_alb_zones" "neg_unsupported" {
  limit = 10
}

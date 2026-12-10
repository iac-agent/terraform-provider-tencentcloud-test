# Negative schema case: the authoritative interface tree (DescribeZones) has
# an empty Request, and the provider schema mirrors that - `zones` is
# Computed-only (response field Zones, never an input).
#
# Verified from the command line because Terraform-core configuration errors
# cannot be captured by `expect_failures`:
#
#   cd <caseDir>/negatives/neg_readonly_zones \
#     && terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins \
#     && terraform validate
#
# Expected: non-zero exit code and an error containing
# "Invalid Configuration for Read-Only Attribute".
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

data "tencentcloud_alb_zones" "neg_readonly" {
  # zones is Computed-only; setting it must be rejected.
  zones = []
}

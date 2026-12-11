provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `resource` is a Required argument of
# tencentcloud_antiddos_protection_resource (ModifyProtectionResource.Resources,
# Required for the binding to exist).
#
# Verified from the command line because a missing Required argument is a
# Terraform core configuration error that `expect_failures` cannot capture:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
resource "tencentcloud_antiddos_protection_resource" "neg_resource" {
  protection_id = "bgp-neg0002"
  # resource intentionally omitted.
  conflict_strategy = "FORCE"
}

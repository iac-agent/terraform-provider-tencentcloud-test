provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `protection_id` is a Required argument of
# tencentcloud_antiddos_protection_resource (ModifyProtectionResource.
# ProtectionId, Required in the authoritative data).
#
# A missing Required argument is a Terraform core configuration error that
# `expect_failures` cannot capture, so it is verified from the command line:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
resource "tencentcloud_antiddos_protection_resource" "neg_protection_id" {
  # protection_id intentionally omitted.
  resource          = "qcs::cvm:ap-guangzhou:uin/100000000001:instance/ins-neg0001"
  conflict_strategy = "REJECT"
}

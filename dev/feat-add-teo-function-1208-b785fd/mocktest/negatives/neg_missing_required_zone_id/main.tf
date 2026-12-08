# Negative schema case: `zone_id` is one of the Required arguments of
# tencentcloud_teo_function_1208 (CreateFunction.Required).
#
# A missing Required argument is a Terraform core configuration error, not a
# checkable assertion, so it cannot be expressed as a `run` block with
# `expect_failures`. It is verified from the command line instead:
#
#   cd <caseDir>/negatives/neg_missing_required_zone_id \
#     && terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins \
#     && terraform validate
#
# Expected: non-zero exit code and an error containing
# "Missing required argument" (The argument "zone_id" is required).
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

resource "tencentcloud_teo_function_1208" "neg_zone_id" {
  # zone_id intentionally omitted.
  name    = "tf-mock-fn"
  content = "addEventListener('fetch', event => { event.respondWith(new Response('hello mock')) })"
  remark  = "missing required zone_id"
}

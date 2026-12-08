# Negative schema case: `name` is one of the Required arguments of
# tencentcloud_teo_function_1208 (CreateFunction.Required).
#
# Verified from the command line because a missing Required argument is a
# Terraform core configuration error that `expect_failures` cannot capture:
#
#   cd <caseDir>/negatives/neg_missing_required_name \
#     && terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins \
#     && terraform validate
#
# Expected: non-zero exit code and an error containing
# "Missing required argument" (The argument "name" is required).
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

resource "tencentcloud_teo_function_1208" "neg_name" {
  zone_id = "zone-mock1208"
  # name intentionally omitted.
  content = "addEventListener('fetch', event => { event.respondWith(new Response('hello mock')) })"
  remark  = "missing required name"
}

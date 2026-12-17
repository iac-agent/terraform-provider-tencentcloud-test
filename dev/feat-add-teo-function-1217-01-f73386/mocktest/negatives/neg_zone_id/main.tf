provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative case: Required argument `zone_id` is missing. Must be rejected by
# Terraform with "Missing required argument".
resource "tencentcloud_teo_function_1217_01" "neg_zone_id" {
  name    = "tf-mock-function"
  content = "addEventListener('fetch', e => { e.respondWith(new Response('hello')); });"
}

provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative case: Required argument `name` is missing. Must be rejected by
# Terraform with "Missing required argument".
resource "tencentcloud_teo_function_1217_01" "neg_name" {
  zone_id = "zone-mock1217"
  content = "addEventListener('fetch', e => { e.respondWith(new Response('hello')); });"
}

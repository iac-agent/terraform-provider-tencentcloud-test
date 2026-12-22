provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `status` is a Required argument of tencentcloud_waf_block_page
# (AddBlockPage.Status, Required). Expected: non-zero exit containing
# "Missing required argument".
resource "tencentcloud_waf_block_page" "neg_status" {
  name = "tf-mock-neg-status"
  # status intentionally omitted.
  content_type = "text/html"
  html         = "<html><body>403</body></html>"
}

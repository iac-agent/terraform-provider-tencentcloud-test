provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `name` is a Required argument of tencentcloud_waf_block_page
# (AddBlockPage.Name, Required). Verified via terraform validate because a missing
# Required argument is a Terraform core configuration error that expect_failures
# cannot capture. Expected: non-zero exit containing "Missing required argument".
resource "tencentcloud_waf_block_page" "neg_name" {
  # name intentionally omitted.
  status       = 403
  content_type = "text/html"
  html         = "<html><body>403</body></html>"
}

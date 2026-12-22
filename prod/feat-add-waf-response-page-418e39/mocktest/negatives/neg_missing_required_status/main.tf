provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

resource "tencentcloud_waf_response_page" "missing_status" {
  name         = "tf-mock-response-page-missing-status"
  content_type = "text/html"
  html         = "<html><body><h1>502 Bad Gateway</h1></body></html>"
}

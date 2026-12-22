provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Minimal tencentcloud_waf_response_page: only the Required arguments
# (name / status / content_type / html). desc, custom_headers and tags are
# Optional and must be accepted as omitted by the provider schema.
resource "tencentcloud_waf_response_page" "minimal" {
  name         = "tf-mock-response-page-minimal"
  status       = 502
  content_type = "text/html"
  html         = "<html><body><h1>502 Bad Gateway</h1></body></html>"
}

# Full tencentcloud_waf_response_page exercising the whole schema surface:
# the Optional scalars plus the nested set blocks custom_headers and tags.
resource "tencentcloud_waf_response_page" "full" {
  name         = "tf-mock-response-page-full"
  status       = 503
  content_type = "application/html"
  html         = "<html><body><h1>503 Service Unavailable</h1></body></html>"
  desc         = "response page created by terraform mock test"

  custom_headers = [
    {
      key   = "X-Mock-Header"
      value = "mock-value"
      type  = "custom"
    },
  ]

  tags = [
    {
      tag_key   = "environment"
      tag_value = "mocktest"
    },
  ]
}

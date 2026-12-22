provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# WAF custom response page (AddResponsePage / DescribeCustomPage /
# DeleteResponsePage, waf v20180125). var.page_name defaults to the per-task
# unique value "ai-online-NEWkkt" so the page can never collide with existing
# custom pages in the executing account. Every configurable attribute is
# RequiresReplace, so the resource has no in-place update path: changing a
# configurable attribute destroys and recreates the page.
resource "tencentcloud_waf_response_page" "example" {
  name         = var.page_name
  status       = 502
  content_type = "text/html"
  html         = "<html><body><h1>502 Bad Gateway</h1><p>response page from terraform online test</p></body></html>"

  custom_headers = [
    {
      key   = "X-Response-By"
      value = "tf-agentflow"
      type  = "custom"
    },
  ]

  desc = var.page_desc

  tags = [
    {
      tag_key   = "createdBy"
      tag_value = "tf-agentflow"
    },
  ]
}

output "response_page_id" {
  description = "Cloud-side id of the created WAF custom response page."
  value       = tencentcloud_waf_response_page.example.id
}

output "response_page_page_id" {
  description = "Numeric page id of the created WAF custom response page."
  value       = tencentcloud_waf_response_page.example.page_id
}

output "response_page_desc" {
  description = "Read-back description of the created WAF custom response page."
  value       = tencentcloud_waf_response_page.example.desc
}

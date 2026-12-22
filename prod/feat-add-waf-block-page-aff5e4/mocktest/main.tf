provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full config: every Optional argument set (custom_headers set of objects with
# key/value/type, desc, tags set of objects with tag_key/tag_value) plus the
# four Required arguments (name / status / content_type / html).
resource "tencentcloud_waf_block_page" "full" {
  name         = "tf-mock-block-page"
  status       = 403
  content_type = "text/html"
  html         = "<html><body>403 Forbidden</body></html>"

  custom_headers = [
    {
      key   = "X-Block"
      value = "denied"
      type  = "custom"
    },
  ]

  desc = "block page created by terraform mock test"

  tags = [
    {
      tag_key   = "env"
      tag_value = "mocktest"
    },
  ]
}

# Minimal config: only the four Required arguments; custom_headers / desc /
# tags omitted (they are Optional+Computed).
resource "tencentcloud_waf_block_page" "minimal" {
  name         = "tf-mock-block-page-minimal"
  status       = 624
  content_type = "application/json"
  html         = "{\"msg\":\"blocked\"}"
}

# Derived values: verifies the computed identity attributes and configured
# arguments are referenceable from outputs.
output "full_id" {
  value = tencentcloud_waf_block_page.full.id
}

output "minimal_page_id" {
  value = tencentcloud_waf_block_page.minimal.page_id
}

output "full_custom_header_keys" {
  value = [for h in tencentcloud_waf_block_page.full.custom_headers : h.key]
}

output "minimal_tag_count" {
  value = length(tencentcloud_waf_block_page.minimal.tags)
}

provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# WAF custom block page (AddBlockPage / DescribeCustomPage / DeleteBlockPage,
# waf v20180125). var.page_name defaults to the per-task unique value
# "ai-online-6o11LC" so the page can never collide with existing custom pages
# in the executing account. All attributes except the computed identity
# (`id`/`page_id`) are RequiresReplace, so the resource has no in-place update:
# changing a configurable attribute destroys and recreates the page.
resource "tencentcloud_waf_block_page" "example" {
  name         = var.page_name
  status       = 403
  content_type = "text/html"
  html         = "<html><body><h1>403 Forbidden</h1><p>blocked by terraform online test</p></body></html>"

  custom_headers = [
    {
      key   = "X-Block-By"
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

output "block_page_id" {
  description = "Cloud-side id of the created WAF custom block page."
  value       = tencentcloud_waf_block_page.example.id
}

output "block_page_desc" {
  description = "Read-back description of the created WAF custom block page."
  value       = tencentcloud_waf_block_page.example.desc
}

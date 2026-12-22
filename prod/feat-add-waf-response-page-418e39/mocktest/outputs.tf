output "minimal_page_id" {
  description = "Cloud generated id of the minimal response page."
  value       = tencentcloud_waf_response_page.minimal.id
}

output "full_page_id" {
  description = "Cloud generated id of the full response page."
  value       = tencentcloud_waf_response_page.full.id
}

output "full_page_name" {
  description = "Name of the full response page."
  value       = tencentcloud_waf_response_page.full.name
}

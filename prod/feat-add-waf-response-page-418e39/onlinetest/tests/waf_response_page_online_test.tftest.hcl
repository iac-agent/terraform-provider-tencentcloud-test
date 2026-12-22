# Online tests for tencentcloud_waf_response_page
# (AddResponsePage / DescribeCustomPage / DeleteResponsePage, waf v20180125).
#
# No override_resource / mock values are used: every run block applies against
# the real cloud and asserts the values read back through DescribeCustomPage.
# The response page created by this config is destroyed automatically at the
# end of `terraform test`, so nothing is left behind.
#
# Coverage:
#  1. apply_create_response_page: Create + Read — id/page_id non-empty, every
#     configured attribute (name / status / content_type / html / desc) and the
#     nested custom_headers / tags sets are read back from the cloud.
#  2. replace_response_page: Update path — every configurable attribute is
#     RequiresReplace (AddResponsePage is the only write API exposed and the
#     provider sets replace modifiers), so changing desc destroys the first page
#     and creates a new one. The new page must be readable with the new desc
#     and a new non-empty id; the old page is destroyed by Terraform.

run "apply_create_response_page" {
  command = apply

  # --- identity returned by AddResponsePage ---
  assert {
    condition     = tencentcloud_waf_response_page.example.id != null && tencentcloud_waf_response_page.example.id != ""
    error_message = "id should be a non-empty response page id returned by AddResponsePage, got: ${tencentcloud_waf_response_page.example.id}"
  }

  assert {
    condition     = can(regex("^[0-9]+$", tencentcloud_waf_response_page.example.id))
    error_message = "the response page id must be numeric, got: ${tencentcloud_waf_response_page.example.id}"
  }

  assert {
    condition     = tencentcloud_waf_response_page.example.page_id > 0
    error_message = "page_id should be a positive numeric id, got: ${tencentcloud_waf_response_page.example.page_id}"
  }

  # --- create arguments echoed by DescribeCustomPage ---
  assert {
    condition     = tencentcloud_waf_response_page.example.name == var.page_name
    error_message = "name should be read back from the cloud as ${var.page_name}, got: ${tencentcloud_waf_response_page.example.name}"
  }

  assert {
    condition     = tencentcloud_waf_response_page.example.status == 502
    error_message = "status should be read back as 502, got: ${tencentcloud_waf_response_page.example.status}"
  }

  assert {
    condition     = tencentcloud_waf_response_page.example.content_type == "text/html"
    error_message = "content_type should be read back as text/html, got: ${tencentcloud_waf_response_page.example.content_type}"
  }

  assert {
    condition     = tencentcloud_waf_response_page.example.html == "<html><body><h1>502 Bad Gateway</h1><p>response page from terraform online test</p></body></html>"
    error_message = "html should be read back verbatim, got: ${tencentcloud_waf_response_page.example.html}"
  }

  assert {
    condition     = tencentcloud_waf_response_page.example.desc == var.page_desc
    error_message = "desc should be read back as ${var.page_desc}, got: ${tencentcloud_waf_response_page.example.desc}"
  }

  # --- optional nested sets ---
  assert {
    condition     = length(tencentcloud_waf_response_page.example.custom_headers) == 1 && tolist(tencentcloud_waf_response_page.example.custom_headers)[0].key == "X-Response-By" && tolist(tencentcloud_waf_response_page.example.custom_headers)[0].value == "tf-agentflow" && tolist(tencentcloud_waf_response_page.example.custom_headers)[0].type == "custom"
    error_message = "custom_headers should contain the configured X-Response-By header, got: ${jsonencode(tencentcloud_waf_response_page.example.custom_headers)}"
  }

  assert {
    condition     = length(tencentcloud_waf_response_page.example.tags) == 1 && tolist(tencentcloud_waf_response_page.example.tags)[0].tag_key == "createdBy" && tolist(tencentcloud_waf_response_page.example.tags)[0].tag_value == "tf-agentflow"
    error_message = "tags should contain the createdBy=tf-agentflow tag, got: ${jsonencode(tencentcloud_waf_response_page.example.tags)}"
  }

  # --- outputs reflect the read-back state ---
  assert {
    condition     = output.response_page_id == tencentcloud_waf_response_page.example.id && output.response_page_desc == var.page_desc
    error_message = "outputs should match the resource read-back state, got id=${output.response_page_id} desc=${output.response_page_desc}"
  }
}

run "replace_response_page" {
  command = apply

  # Every configurable attribute of this resource is RequiresReplace, so
  # changing desc must destroy the first page and create a new one.
  variables {
    page_desc = "created by terraform online test (recreated)"
  }

  assert {
    condition     = tencentcloud_waf_response_page.example.id != null && tencentcloud_waf_response_page.example.id != ""
    error_message = "recreated response page should still carry a non-empty id, got: ${tencentcloud_waf_response_page.example.id}"
  }

  assert {
    condition     = tencentcloud_waf_response_page.example.id != run.apply_create_response_page.response_page_id
    error_message = "RequiresReplace on desc should create a new page with a new id, old=${run.apply_create_response_page.response_page_id} new=${tencentcloud_waf_response_page.example.id}"
  }

  assert {
    condition     = output.response_page_desc == "created by terraform online test (recreated)"
    error_message = "the response_page_desc output should reflect the recreated page description, got: ${output.response_page_desc}"
  }

  assert {
    condition     = output.response_page_id == tencentcloud_waf_response_page.example.id
    error_message = "the response_page_id output should match the resource id, got: ${output.response_page_id}"
  }

  assert {
    condition     = tencentcloud_waf_response_page.example.desc == "created by terraform online test (recreated)"
    error_message = "desc should be read back as the new value after replace, got: ${tencentcloud_waf_response_page.example.desc}"
  }

  assert {
    condition     = tencentcloud_waf_response_page.example.name == var.page_name && tencentcloud_waf_response_page.example.status == 502 && tencentcloud_waf_response_page.example.content_type == "text/html"
    error_message = "recreated page should keep the configured name/status/content_type, got name=${tencentcloud_waf_response_page.example.name} status=${tencentcloud_waf_response_page.example.status} content_type=${tencentcloud_waf_response_page.example.content_type}"
  }

  assert {
    condition     = tencentcloud_waf_response_page.example.html == "<html><body><h1>502 Bad Gateway</h1><p>response page from terraform online test</p></body></html>"
    error_message = "recreated page should keep the configured html, got: ${tencentcloud_waf_response_page.example.html}"
  }

  assert {
    condition     = length(tencentcloud_waf_response_page.example.custom_headers) == 1 && length(tencentcloud_waf_response_page.example.tags) == 1
    error_message = "recreated page should keep the configured custom_headers and tags, got headers=${jsonencode(tencentcloud_waf_response_page.example.custom_headers)} tags=${jsonencode(tencentcloud_waf_response_page.example.tags)}"
  }
}

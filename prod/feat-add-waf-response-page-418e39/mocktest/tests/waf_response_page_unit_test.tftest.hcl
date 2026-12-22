# Mock tests for tencentcloud_waf_response_page
# (AddResponsePage / DescribeCustomPage / DeleteResponsePage, waf v20180125).
#
# Schema authority: the resource exposes the four Required arguments
# name (string) / status (int) / content_type (string) / html (string), the
# Optional+Computed arguments custom_headers (set of {key,value,type}) /
# desc (string) / tags (set of {tag_key,tag_value}), and the Computed identity
# attributes id (string) / page_id (int).
#
# Coverage:
#  1. plan with the full config -> schema accepts every Optional argument;
#  2. plan with the minimal config (only Required arguments) -> Optional
#     arguments may be omitted;
#  3. apply with override_resource -> configuration accepted, computed
#     identity attributes resolve, outputs/references resolve;
#  4. Required-argument negatives (neg_missing_required_name /
#     neg_missing_required_status) are verified from the command line
#     (negatives/ + run_negatives.sh) because "Missing required argument" is a
#     Terraform core config error that expect_failures cannot capture.

override_resource {
  target = tencentcloud_waf_response_page.full
  values = {
    id      = "1765432102"
    page_id = 1765432102
    desc    = "response page created by terraform mock test"
  }
}

override_resource {
  target = tencentcloud_waf_response_page.minimal
  values = {
    id      = "1765432101"
    page_id = 1765432101
  }
}

# Full config schema plan: name / status / content_type / html and the nested
# sets custom_headers / tags are validated against the provider schema.
run "full_config_plan" {
  command = plan

  assert {
    condition     = tencentcloud_waf_response_page.full.name == "tf-mock-response-page-full" && tencentcloud_waf_response_page.full.status == 503 && tencentcloud_waf_response_page.full.content_type == "application/html"
    error_message = "Required arguments name / status / content_type should keep configured values during plan"
  }

  assert {
    condition     = tencentcloud_waf_response_page.full.html == "<html><body><h1>503 Service Unavailable</h1></body></html>" && tencentcloud_waf_response_page.full.desc == "response page created by terraform mock test"
    error_message = "Required html and Optional desc should be accepted by the schema and planned"
  }

  assert {
    condition     = tencentcloud_waf_response_page.full.custom_headers != null && length(tencentcloud_waf_response_page.full.custom_headers) == 1 && tencentcloud_waf_response_page.full.tags != null && length(tencentcloud_waf_response_page.full.tags) == 1
    error_message = "custom_headers and tags should be accepted by the schema as sets of objects"
  }
}

# Minimal config schema plan: Optional+Computed arguments omitted must pass.
run "minimal_config_plan" {
  command = plan

  assert {
    condition     = tencentcloud_waf_response_page.minimal.name == "tf-mock-response-page-minimal" && tencentcloud_waf_response_page.minimal.status == 502 && tencentcloud_waf_response_page.minimal.content_type == "text/html" && tencentcloud_waf_response_page.minimal.html == "<html><body><h1>502 Bad Gateway</h1></body></html>"
    error_message = "minimal Required-only config should plan successfully with configured values"
  }
}

# Apply with override_resource: configuration accepted by the provider, mocked
# identity attributes resolvable and outputs referenceable.
run "full_config_apply" {
  command = apply

  assert {
    condition     = tencentcloud_waf_response_page.full.id == "1765432102" && tencentcloud_waf_response_page.full.page_id == 1765432102
    error_message = "resource id and page_id should resolve to the mocked identity"
  }

  assert {
    condition     = output.full_page_id == "1765432102" && output.full_page_name == "tf-mock-response-page-full"
    error_message = "outputs referencing the resource identity and configured name should resolve"
  }

  assert {
    condition     = tencentcloud_waf_response_page.full.desc == "response page created by terraform mock test"
    error_message = "configured desc should survive into state"
  }

  assert {
    condition     = contains([for h in tencentcloud_waf_response_page.full.custom_headers : h.key], "X-Mock-Header") && contains([for t in tencentcloud_waf_response_page.full.tags : t.tag_key], "environment")
    error_message = "configured custom_headers and tags nested values should be referenceable in state"
  }
}

run "minimal_config_apply" {
  command = apply

  assert {
    condition     = tencentcloud_waf_response_page.minimal.id == "1765432101" && tencentcloud_waf_response_page.minimal.page_id == 1765432101 && output.minimal_page_id == "1765432101"
    error_message = "minimal resource identity should resolve through state and output"
  }

  assert {
    condition     = tencentcloud_waf_response_page.minimal.name == "tf-mock-response-page-minimal" && tencentcloud_waf_response_page.minimal.status == 502
    error_message = "minimal configured name and status should be persisted in state"
  }
}

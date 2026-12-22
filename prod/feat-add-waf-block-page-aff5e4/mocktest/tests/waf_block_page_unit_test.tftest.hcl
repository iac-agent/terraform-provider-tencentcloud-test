# Mock tests for tencentcloud_waf_block_page (AddBlockPage / DescribeCustomPage /
# DeleteBlockPage, WAF v20180125).
#
# Schema authority: the resource exposes the four Required arguments
# name / status / content_type / html, the Optional+Computed arguments
# custom_headers (set of {key,value,type}) / desc / tags (set of
# {tag_key,tag_value}), and the Computed identity attributes id / page_id.
# (The cloud-side page Id is surfaced as `id` plus the computed `page_id`, since
# `id` is Terraform's resource identity.)
#
# Coverage:
#  1. plan with the full config -> schema accepts every Optional argument;
#  2. plan with the minimal config (only Required arguments) -> Optional
#     arguments may be omitted;
#  3. apply with override_resource -> configuration accepted, computed/computed
#     identity attributes resolve, outputs/references resolve;
#  4. Required-argument negatives (neg_name / neg_status) are verified from the
#     command line (negatives/ + run_negatives.sh) because "Missing required
#     argument" is a Terraform core config error that expect_failures cannot
#     capture.

override_resource {
  target = tencentcloud_waf_block_page.full
  values = {
    id      = "10001"
    page_id = "10001"
    desc    = "block page created by terraform mock test"
  }
}

override_resource {
  target = tencentcloud_waf_block_page.minimal
  values = {
    id      = "10002"
    page_id = "10002"
  }
}

# Full config schema plan: name / status / content_type / html and the nested
# sets custom_headers / tags are validated against the provider schema.
run "full_config_plan" {
  command = plan

  assert {
    condition     = tencentcloud_waf_block_page.full.name == "tf-mock-block-page" && tencentcloud_waf_block_page.full.status == 403 && tencentcloud_waf_block_page.full.content_type == "text/html"
    error_message = "Required arguments name / status / content_type should keep configured values during plan"
  }

  assert {
    condition     = tencentcloud_waf_block_page.full.custom_headers != null && length(tencentcloud_waf_block_page.full.custom_headers) == 1
    error_message = "custom_headers should be accepted by the schema as a set of objects"
  }

  assert {
    condition     = tencentcloud_waf_block_page.full.tags != null && length(tencentcloud_waf_block_page.full.tags) == 1
    error_message = "tags should be accepted by the schema as a set of objects"
  }
}

# Minimal config schema plan: Optional+Computed arguments omitted must pass.
run "minimal_config_plan" {
  command = plan

  assert {
    condition     = tencentcloud_waf_block_page.minimal.name == "tf-mock-block-page-minimal" && tencentcloud_waf_block_page.minimal.status == 624 && tencentcloud_waf_block_page.minimal.content_type == "application/json"
    error_message = "Required arguments should keep configured values during plan"
  }
}

# Apply with override_resource: configuration accepted by the provider, mocked
# identity attributes resolvable and outputs referenceable.
run "full_config_apply" {
  command = apply

  assert {
    condition     = tencentcloud_waf_block_page.full.id == "10001" && tencentcloud_waf_block_page.full.page_id == "10001"
    error_message = "resource id and page_id should resolve to the mocked identity"
  }

  assert {
    condition     = output.full_id == "10001"
    error_message = "output referencing the resource id should resolve"
  }

  assert {
    condition     = tencentcloud_waf_block_page.full.desc == "block page created by terraform mock test"
    error_message = "configured desc should survive into state"
  }

  assert {
    condition     = contains(output.full_custom_header_keys, "X-Block")
    error_message = "custom_headers nested key should be referenceable via the configured set"
  }
}

run "minimal_config_apply" {
  command = apply

  assert {
    condition     = tencentcloud_waf_block_page.minimal.id == "10002" && output.minimal_page_id == "10002"
    error_message = "minimal resource identity should resolve through state and output"
  }

  assert {
    condition     = output.minimal_tag_count == 0 || output.minimal_tag_count == null
    error_message = "omitted tags should not materialize configured entries"
  }
}

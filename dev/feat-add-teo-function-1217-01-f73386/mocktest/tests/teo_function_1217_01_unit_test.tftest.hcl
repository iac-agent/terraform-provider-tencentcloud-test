# Mock tests for the tencentcloud_teo_function_1217_01 resource
# (CreateFunction / DescribeFunctions / ModifyFunction / DeleteFunction,
#  TEO v20220901).
#
# Authoritative schema (IACP interface tree + provider schema):
#   zone_id     string  Required, RequiresReplace
#   name        string  Required, RequiresReplace
#   content     string  Required
#   remark      string  Optional+Computed
#   id          string  Computed  (`zone_id#function_id`)
#   function_id string  Computed
#
# override_resource replaces the resource result, so the provider CRUD never
# calls the cloud API. What a mock test can really validate is the schema
# layer (plan validates the configuration against the provider schema) plus
# the resolution of outputs/attribute types; the cloud response mapping is
# covered by the Go unit tests in the provider repository.

override_resource {
  target = tencentcloud_teo_function_1217_01.minimal
  values = {
    id          = "zone-mock1217#fn-mock-0001"
    function_id = "fn-mock-0001"
    remark      = "mock remark 0001"
  }
}

override_resource {
  target = tencentcloud_teo_function_1217_01.full
  values = {
    id          = "zone-mock1217#fn-mock-0002"
    function_id = "fn-mock-0002"
  }
}

# Schema layer: only the Required arguments are configured; the
# Optional+Computed remark is omitted -> the plan must be accepted.
run "plan_minimal_required_only" {
  command = plan

  assert {
    condition     = tencentcloud_teo_function_1217_01.minimal.zone_id == "zone-mock1217"
    error_message = "zone_id (Required) should keep the configured site id"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.minimal.name == "tf-mock-minimal"
    error_message = "name (Required) should keep the configured function name"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.minimal.content == "addEventListener('fetch', e => { e.respondWith(new Response('hello')); });"
    error_message = "content (Required) should keep the configured JavaScript code"
  }
}

# Schema layer: all arguments including the Optional remark are accepted.
run "plan_full_with_remark" {
  command = plan

  assert {
    condition     = tencentcloud_teo_function_1217_01.full.remark == "created by mock test 1217"
    error_message = "remark (Optional) should keep the configured description"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.full.name == "tf-mock-function"
    error_message = "name should come from var.name"
  }
}

# Apply + override (minimal): the configuration is accepted by the provider,
# the composite id and function_id resolve, and outputs project them.
run "apply_minimal" {
  command = apply

  assert {
    condition     = tencentcloud_teo_function_1217_01.minimal.id == "zone-mock1217#fn-mock-0001"
    error_message = "id should resolve to the mocked zone_id#function_id composite id"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.minimal.function_id == "fn-mock-0001"
    error_message = "function_id should resolve to the mocked function id"
  }

  assert {
    condition     = output.minimal_id == "zone-mock1217#fn-mock-0001" && output.minimal_function_id == "fn-mock-0001"
    error_message = "the id / function_id outputs must resolve from the resource attributes"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.minimal.content == "addEventListener('fetch', e => { e.respondWith(new Response('hello')); });"
    error_message = "the configured content should be preserved in state"
  }
}

# Apply + override (full): all arguments supplied through variables; the
# remark is preserved and the full_id output resolves.
run "apply_full_from_variables" {
  command = apply

  assert {
    condition     = tencentcloud_teo_function_1217_01.full.remark == "created by mock test 1217"
    error_message = "the configured remark should be preserved in state"
  }

  assert {
    condition     = output.full_id == "zone-mock1217#fn-mock-0002"
    error_message = "full_id output should resolve to the mocked composite id"
  }
}

# Update planning: changing only content keeps the resource identity (id is
# carried over from state) and plans the new content in place.
run "plan_update_content_in_place" {
  command = plan

  variables {
    content = "addEventListener('fetch', e => { e.respondWith(new Response('updated')); });"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.full.content == "addEventListener('fetch', e => { e.respondWith(new Response('updated')); });"
    error_message = "the planned content should reflect the new variable value"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.full.id == "zone-mock1217#fn-mock-0002"
    error_message = "content is updatable in place, so id must be carried over from state"
  }

  assert {
    condition     = tencentcloud_teo_function_1217_01.full.name == "tf-mock-function"
    error_message = "name must not change when only content changes"
  }
}

# Mock tests for the tencentcloud_teo_function_1208 resource
# (CreateFunction / DescribeFunctions / ModifyFunction / DeleteFunction,
#  TEO v2022-09-01).
#
# Authoritative data (IACP interface tree + provider schema):
#   zone_id  string  Required    (+ RequiresReplace)
#   name     string  Required    (+ RequiresReplace)
#   content  string  Required
#   remark   string  Optional
#   id       string  Computed    (`zone_id#function_id`)
#   timeouts { create, update }  Optional block
#
# override_resource replaces the resource values, so the provider Create/Read
# implementations never call the cloud API. What these runs really verify is
# the schema layer (plan validates the configuration against the provider
# schema, which is where the provider actually has validation power) plus the
# resolution of references/outputs. The cloud-side behaviour is covered by the
# Go unit tests in the provider repository and by the online tests.
#
# Mock values are self-invented but internally consistent: the mocked id is
# composed as `zone_id#function_id` exactly like the provider documents it.

override_resource {
  target = tencentcloud_teo_function_1208.full
  values = {
    id      = "zone-mock1208#fn-mock0001"
    zone_id = "zone-mock1208"
    name    = "tf-mock-fn"
    content = "addEventListener('fetch', event => { event.respondWith(new Response('hello mock')) })"
    remark  = "created by mock test"
  }
}

override_resource {
  target = tencentcloud_teo_function_1208.minimal
  values = {
    id      = "zone-mock1208#fn-mock0002"
    zone_id = "zone-mock1208"
    name    = "tf-mock-fn-minimal"
    content = "addEventListener('fetch', event => { event.respondWith(new Response('hello mock')) })"
  }
}

override_resource {
  target = tencentcloud_teo_function_1208.with_timeouts
  values = {
    id      = "zone-mock1208#fn-mock0003"
    zone_id = "zone-mock1208"
    name    = "tf-mock-fn-timeouts"
    content = "addEventListener('fetch', event => { event.respondWith(new Response('hello mock')) })"
    remark  = "function with custom timeouts"
  }
}

# Schema layer: every required argument supplied through input variables, the
# Optional `remark` present (full), absent (minimal) and the Optional
# `timeouts` block accepted (with_timeouts). All three must plan successfully.
run "plan_all_configurations" {
  command = plan

  assert {
    condition     = tencentcloud_teo_function_1208.full.zone_id == var.zone_id
    error_message = "zone_id (Required) should keep the configured site id"
  }

  assert {
    condition     = tencentcloud_teo_function_1208.full.name == var.function_name && tencentcloud_teo_function_1208.full.content == var.function_content
    error_message = "name / content (Required) should keep the values passed through input variables"
  }

  assert {
    condition     = tencentcloud_teo_function_1208.full.remark == var.function_remark
    error_message = "remark (Optional) should keep the configured description"
  }

  assert {
    condition     = tencentcloud_teo_function_1208.minimal.remark == null
    error_message = "an omitted Optional remark must stay null and must not break the plan"
  }

  assert {
    condition     = tencentcloud_teo_function_1208.with_timeouts.timeouts.create == "20m" && tencentcloud_teo_function_1208.with_timeouts.timeouts.update == "15m"
    error_message = "the Optional timeouts block should keep the configured create/update durations"
  }
}

# Apply + override: the configuration with every argument set is accepted
# end-to-end by the provider, the mocked composite id is written to state and
# the output references resolve to the mocked values.
run "apply_full_function" {
  command = apply

  assert {
    condition     = tencentcloud_teo_function_1208.full.id == "zone-mock1208#fn-mock0001"
    error_message = "id should be the composite `zone_id#function_id` string"
  }

  assert {
    condition     = strcontains(tencentcloud_teo_function_1208.full.id, "#") && startswith(tencentcloud_teo_function_1208.full.id, "${tencentcloud_teo_function_1208.full.zone_id}#")
    error_message = "id must stay addressable as `zone_id#function_id` so the zone can be recovered from it"
  }

  assert {
    condition     = output.full_id == "zone-mock1208#fn-mock0001" && output.full_zone_id == var.zone_id && output.full_name == var.function_name
    error_message = "outputs over the resource id / zone_id / name references should resolve"
  }
}

# Apply + override: minimal configuration (no remark, no timeouts) is accepted,
# the Optional remark stays null in state and the timeouts block configuration
# does not interfere with the id/output resolution.
run "apply_minimal_and_timeouts" {
  command = apply

  assert {
    condition     = tencentcloud_teo_function_1208.minimal.id == "zone-mock1208#fn-mock0002" && output.minimal_remark == null
    error_message = "the minimal configuration should keep its mocked id and a null remark"
  }

  assert {
    condition     = tencentcloud_teo_function_1208.with_timeouts.id == "zone-mock1208#fn-mock0003" && output.with_timeouts_id == "zone-mock1208#fn-mock0003"
    error_message = "a configuration using a custom timeouts block should still resolve its composite id"
  }
}

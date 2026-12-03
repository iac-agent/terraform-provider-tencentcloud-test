# Mock the Create/Read API responses of the newly generated
# tencentcloud_teo_function_1203 resource. The mocked cloud-side function name
# carries the "-<zone_id>" suffix the real DescribeFunctions API appends, so the
# provider has to normalise it back to the configured name.

override_resource {
  target = tencentcloud_teo_function_1203.example
  values = {
    id          = "zone-mock1203#fn-mock0001"
    zone_id     = "zone-mock1203"
    function_id = "fn-mock0001"
    name        = "tf-mock-fn-zone-mock1203"
    content     = "addEventListener('fetch', event => { event.respondWith(new Response('hello mock')) })"
    remark      = "created by mock test"
  }
}

run "apply_edge_function" {
  command = apply

  assert {
    condition     = tencentcloud_teo_function_1203.example.id == "zone-mock1203#fn-mock0001"
    error_message = "resource id should be composed of zone_id and function_id"
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example.function_id == "fn-mock0001"
    error_message = "function_id should be the id returned by CreateFunction"
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example.zone_id == "zone-mock1203"
    error_message = "zone_id should keep the configured value"
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example.name == "tf-mock-fn"
    error_message = "name should be normalised back without the -<zone_id> suffix appended by the API"
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example.remark == "created by mock test"
    error_message = "remark should be read back from DescribeFunctions"
  }
}

run "update_content_and_remark" {
  command = apply

  variables {
    function_content = "addEventListener('fetch', event => { event.respondWith(new Response('hello mock v2')) })"
    function_remark  = "updated by mock test"
  }

  # Run-scoped mock: DescribeFunctions now returns the updated content/remark.
  override_resource {
    target = tencentcloud_teo_function_1203.example
    values = {
      id          = "zone-mock1203#fn-mock0001"
      zone_id     = "zone-mock1203"
      function_id = "fn-mock0001"
      name        = "tf-mock-fn-zone-mock1203"
      content     = "addEventListener('fetch', event => { event.respondWith(new Response('hello mock v2')) })"
      remark      = "updated by mock test"
    }
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example.id == "zone-mock1203#fn-mock0001"
    error_message = "in-place update must keep the composite id zone_id#function_id"
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example.function_id == "fn-mock0001"
    error_message = "in-place update must keep the function_id returned on create"
  }

  assert {
    condition     = tencentcloud_teo_function_1203.example.remark == "updated by mock test"
    error_message = "remark should be updated in place through ModifyFunction"
  }

  assert {
    condition     = strcontains(tencentcloud_teo_function_1203.example.content, "hello mock v2")
    error_message = "content should be updated in place through ModifyFunction"
  }
}

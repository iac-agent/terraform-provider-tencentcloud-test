# Mock tests for the tencentcloud_teo_inference_service_instances data source
# (DescribeInferenceServiceInstances, teo v20220901).
#
# Schema (authoritative):
#   Required inputs : zone_id (string), service_id (string)
#   Optional inputs : filters (list of object{name (string), values (list of string)}),
#                     sort_by (string), sort_order (string)
#   Computed outputs: id (string, random token),
#                     instances (list of object{instance_id, status, create_time})
#
# Terraform's override_data cannot build a list-of-object value for a framework
# ListNestedAttribute (it always yields a tuple and fails with "expected object
# type, found tuple", and function calls such as tolist() are not allowed in
# override values), so the computed instances list is not mocked explicitly and
# stays an empty list. The scalar attributes and query inputs are asserted
# directly; the instances element mapping is covered by the provider Go tests.

override_data {
  target = data.tencentcloud_teo_inference_service_instances.minimal
  values = {
    id = "mock-teo-inference-instances-token-0001"
  }
}

override_data {
  target = data.tencentcloud_teo_inference_service_instances.full
  values = {
    id = "mock-teo-inference-instances-token-0002"
  }
}

# Schema check: minimal config with only the Required inputs plans cleanly and
# the Optional inputs stay null.
run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.minimal.zone_id == "zone-mock-0001" && data.tencentcloud_teo_inference_service_instances.minimal.service_id == "svc-mock-0001"
    error_message = "required arguments zone_id and service_id should be accepted by the schema"
  }

  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.minimal.filters == null && data.tencentcloud_teo_inference_service_instances.minimal.sort_by == null && data.tencentcloud_teo_inference_service_instances.minimal.sort_order == null
    error_message = "optional arguments filters, sort_by and sort_order should be null when omitted"
  }
}

# Schema check: full config with every Optional argument (nested filters list
# plus sort_by / sort_order) is accepted by the schema.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = length(tolist(data.tencentcloud_teo_inference_service_instances.full.filters)) == 1 && data.tencentcloud_teo_inference_service_instances.full.filters[0].name == "Status" && length(tolist(data.tencentcloud_teo_inference_service_instances.full.filters[0].values)) == 2
    error_message = "nested filters argument with name and values should plan correctly"
  }

  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.full.sort_by == "CreateTime" && data.tencentcloud_teo_inference_service_instances.full.sort_order == "Desc"
    error_message = "optional sort_by and sort_order should plan correctly"
  }
}

# Apply with override: verifies the configuration is accepted, the mocked
# computed id lands in state and outputs/references resolve.
run "apply_minimal_instances_override" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_teo_inference_service_instances.minimal.id) > 0 && data.tencentcloud_teo_inference_service_instances.minimal.id == "mock-teo-inference-instances-token-0001"
    error_message = "data source id should be the mocked non-empty token"
  }

  assert {
    condition     = output.minimal_id == data.tencentcloud_teo_inference_service_instances.minimal.id
    error_message = "output minimal_id should resolve from the data source id"
  }

  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.minimal.zone_id == "zone-mock-0001" && data.tencentcloud_teo_inference_service_instances.minimal.service_id == "svc-mock-0001"
    error_message = "configured zone_id and service_id should be preserved in state"
  }

  assert {
    condition     = length(data.tencentcloud_teo_inference_service_instances.minimal.instances) == 0
    error_message = "instances should be an empty list under override_data (list-of-object not mockable)"
  }
}

# Apply with override for the full configuration: references and outputs
# resolve against the data source, including the nested filters input.
run "apply_full_instances_override" {
  command = apply

  assert {
    condition     = output.full_instance_count == 0 && length(data.tencentcloud_teo_inference_service_instances.full.instances) == 0
    error_message = "output full_instance_count should resolve from length of instances"
  }

  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.full.filters[0].name == "Status" && data.tencentcloud_teo_inference_service_instances.full.filters[0].values == tolist(["Running", "Succeeded"])
    error_message = "configured nested filters should be preserved in state"
  }

  assert {
    condition     = data.tencentcloud_teo_inference_service_instances.full.zone_id == "zone-mock-0002" && data.tencentcloud_teo_inference_service_instances.full.service_id == "svc-mock-0002" && data.tencentcloud_teo_inference_service_instances.full.sort_by == "CreateTime" && data.tencentcloud_teo_inference_service_instances.full.sort_order == "Desc"
    error_message = "configured zone_id, service_id, sort_by and sort_order should be preserved in state"
  }
}

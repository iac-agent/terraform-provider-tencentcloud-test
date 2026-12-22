# Mock tests for the tencentcloud_cetcd_instances data source
# (DescribeEtcdInstances, cetcd v20220325).
#
# Schema (authoritative):
#   Optional inputs : instance_ids (list of string), filters (list of object{name, values})
#   Computed outputs: id (random token), etcds (list of object
#                     {instance_id, name, description, vpc_id, version, status,
#                      members[{name,version,zone,status}], endpoint,
#                      deletion_protection})

override_data {
  target = data.tencentcloud_cetcd_instances.all
  values = {
    id = "mock-cetcd-instances-token-0001"
  }
}

override_data {
  target = data.tencentcloud_cetcd_instances.by_ids
  values = {
    id = "mock-cetcd-instances-token-0002"
  }
}

override_data {
  target = data.tencentcloud_cetcd_instances.by_filters
  values = {
    id = "mock-cetcd-instances-token-0003"
  }
}

# Schema check: all query inputs are Optional, so omitting them must plan cleanly.
run "plan_no_inputs" {
  command = plan

  assert {
    condition     = data.tencentcloud_cetcd_instances.all.instance_ids == null
    error_message = "instance_ids should be null when omitted"
  }

  assert {
    condition     = data.tencentcloud_cetcd_instances.all.filters == null
    error_message = "filters should be null when omitted"
  }
}

# Schema check: instance_ids list-of-string input is accepted.
run "plan_with_instance_ids" {
  command = plan
}

# Schema check: filters nested object {name, values} input is accepted.
run "plan_with_filters" {
  command = plan
}

# Apply with override: verifies config acceptance, outputs and references resolve.
run "apply_instances_override" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_cetcd_instances.all.id) > 0
    error_message = "data source id should be a non-empty token"
  }

  assert {
    condition     = output.all_id == data.tencentcloud_cetcd_instances.all.id
    error_message = "output all_id should resolve from the data source id"
  }

  assert {
    condition     = output.by_ids_instance_count == length(data.tencentcloud_cetcd_instances.by_ids.etcds)
    error_message = "output by_ids_instance_count should resolve from etcds"
  }

  assert {
    condition     = output.by_filters_id == data.tencentcloud_cetcd_instances.by_filters.id
    error_message = "output by_filters_id should resolve from the data source id"
  }
}

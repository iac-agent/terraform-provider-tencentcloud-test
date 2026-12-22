# Mock tests for the tencentcloud_cetcd_rpc_method_list data source
# (DescribeRPCMethodList, cetcd v20220325).
#
# Schema authority (assess conclusion / provider schema):
#   Required inputs : instance_id (string), pod_name (string)
#   Computed output : id (string, random token from fwHelper.BuildToken()),
#                     method_list (list of object { name (string) })
#
# Important facts driving this suite:
#  * The cloud API's Offset / Limit parameters are consumed internally for
#    paging by the provider, so the data source schema exposes ONLY
#    instance_id and pod_name as arguments. Any config using offset/limit or
#    method_list as an input would be rejected by schema validation.
#  * In override mode the provider Read does not execute; the mocked values are
#    what the state receives. The schema-level assertions (plan with both
#    Required arguments, plan rejecting unknown arguments) are the parts with
#    real validation power against the provider.
#  * Required-argument negatives (neg_instance_id / neg_pod_name) are verified
#    from the command line (negatives/ + run_negatives.sh): a missing Required
#    argument raises a Terraform core configuration error that run-block
#    expect_failures cannot capture.

override_data {
  target = data.tencentcloud_cetcd_rpc_method_list.single
  values = {
    id          = "bW9jay10b2tlbi0xMjM0NTY3ODkw"
  }
}

override_data {
  target = data.tencentcloud_cetcd_rpc_method_list.other_pod
  values = {
    id          = "bW9jay10b2tlbi0xMjM0NTY3ODkw"
  }
}

# Schema plan: the minimal configuration carrying both Required arguments
# (instance_id / pod_name) must be accepted by the provider schema.
run "plan_required_args" {
  command = plan

  assert {
    condition     = data.tencentcloud_cetcd_rpc_method_list.single.instance_id == "etcd-mock1234" && data.tencentcloud_cetcd_rpc_method_list.single.pod_name == "etcd-mock1234-etcd-0"
    error_message = "Required arguments instance_id and pod_name should be accepted by the schema and keep configured values"
  }

  assert {
    condition     = data.tencentcloud_cetcd_rpc_method_list.single.id == "bW9jay10b2tlbi0xMjM0NTY3ODkw"
    error_message = "id should resolve to the mocked token supplied by override_data"
  }

  assert {
    condition     = length(data.tencentcloud_cetcd_rpc_method_list.single.method_list) == 0
    error_message = "method_list should be an empty list under override_data (list-of-object not mockable)"
  }
}

# Apply with override_data: configuration accepted by the provider, the
# mocked computed values resolve, and outputs / references are resolvable.
run "query_rpc_method_list" {
  command = apply

  assert {
    condition     = data.tencentcloud_cetcd_rpc_method_list.single.instance_id == "etcd-mock1234" && data.tencentcloud_cetcd_rpc_method_list.single.pod_name == "etcd-mock1234-etcd-0"
    error_message = "instance_id / pod_name should be preserved in state"
  }

  assert {
    condition     = data.tencentcloud_cetcd_rpc_method_list.single.id != "" && data.tencentcloud_cetcd_rpc_method_list.single.id == "bW9jay10b2tlbi0xMjM0NTY3ODkw"
    error_message = "id should resolve to the mocked random token"
  }

  assert {
    condition     = length(data.tencentcloud_cetcd_rpc_method_list.single.method_list) == 0
    error_message = "method_list should resolve to an empty list of { name } under override_data"
  }

  assert {
    condition     = output.single_id == data.tencentcloud_cetcd_rpc_method_list.single.id && output.single_method_list != null
    error_message = "outputs referencing the data source should resolve"
  }
}

# Second pod in the same instance: same schema, different Required pod_name
# must also be accepted (config values carried through to state).
run "query_other_pod" {
  command = apply

  assert {
    condition     = data.tencentcloud_cetcd_rpc_method_list.other_pod.instance_id == "etcd-mock1234" && data.tencentcloud_cetcd_rpc_method_list.other_pod.pod_name == "etcd-mock1234-etcd-1"
    error_message = "pod_name should distinguish pods inside the same etcd instance"
  }

  assert {
    condition     = data.tencentcloud_cetcd_rpc_method_list.other_pod.id != ""
    error_message = "data source id should be a non-empty token"
  }
}

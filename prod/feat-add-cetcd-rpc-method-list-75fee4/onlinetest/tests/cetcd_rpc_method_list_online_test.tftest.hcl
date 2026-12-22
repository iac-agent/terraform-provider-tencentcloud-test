# Online tests for the tencentcloud_cetcd_rpc_method_list data source
# (DescribeRPCMethodList, cetcd v20220325).
#
# No override_data / mock values are used: the run blocks apply the data block
# against the real cloud API and assert the actual DescribeRPCMethodList
# response. The query is read-only and creates nothing on the cloud; the only
# managed object (terraform_data.dependency_guard) is a local, zero-cost,
# fully destroyable guard.
#
# Dependency ids are injected as variables (instance_id / pod_name) from the
# "01 执行前置" dependency form (TF_VAR_instance_id / TF_VAR_pod_name).

run "query_rpc_method_list" {
  command = apply

  assert {
    condition     = data.tencentcloud_cetcd_rpc_method_list.method_list.id != ""
    error_message = "data source id should be a non-empty random token"
  }

  assert {
    condition     = data.tencentcloud_cetcd_rpc_method_list.method_list.instance_id == var.instance_id && data.tencentcloud_cetcd_rpc_method_list.method_list.pod_name == var.pod_name
    error_message = "instance_id / pod_name should be preserved in state exactly as configured"
  }

  assert {
    condition     = data.tencentcloud_cetcd_rpc_method_list.method_list.method_list != null
    error_message = "method_list should resolve to a (possibly empty) list of { name } from the real cloud response"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_cetcd_rpc_method_list.method_list.method_list :
      item.name != null && item.name != ""
    ])
    error_message = "every gRPC method item returned by DescribeRPCMethodList should carry a non-empty name"
  }
}

run "query_rpc_method_list_repeat" {
  command = apply

  assert {
    condition     = data.tencentcloud_cetcd_rpc_method_list.method_list.id != ""
    error_message = "repeated read should still return a non-empty random token id"
  }

  assert {
    condition     = data.tencentcloud_cetcd_rpc_method_list.method_list.instance_id == var.instance_id && data.tencentcloud_cetcd_rpc_method_list.method_list.pod_name == var.pod_name
    error_message = "repeated read should keep instance_id / pod_name as configured"
  }

  assert {
    condition     = data.tencentcloud_cetcd_rpc_method_list.method_list.method_list != null && length(data.tencentcloud_cetcd_rpc_method_list.method_list.method_list) >= 0
    error_message = "repeated DescribeRPCMethodList read should return a well-formed list"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_cetcd_rpc_method_list.method_list.method_list :
      item.name != null && item.name != ""
    ])
    error_message = "repeated read should return method items each with a non-empty name"
  }
}

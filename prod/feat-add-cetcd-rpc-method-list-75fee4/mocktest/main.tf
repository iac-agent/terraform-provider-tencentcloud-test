provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Query the gRPC method list of an etcd cluster pod
# (DescribeRPCMethodList, cetcd v20220325).
#
# Schema authority (assess conclusion):
#   Required inputs : instance_id (string), pod_name (string)
#   Computed output : id (string, random token), method_list (list of { name })
#
# Note: Offset / Limit exist on the cloud API request but the provider pages
# internally, so the data source schema exposes only instance_id / pod_name.

data "tencentcloud_cetcd_rpc_method_list" "single" {
  instance_id = "etcd-mock1234"
  pod_name    = "etcd-mock1234-etcd-0"
}

data "tencentcloud_cetcd_rpc_method_list" "other_pod" {
  instance_id = "etcd-mock1234"
  pod_name    = "etcd-mock1234-etcd-1"
}

output "single_method_list" {
  value = data.tencentcloud_cetcd_rpc_method_list.single.method_list
}

output "single_id" {
  value = data.tencentcloud_cetcd_rpc_method_list.single.id
}

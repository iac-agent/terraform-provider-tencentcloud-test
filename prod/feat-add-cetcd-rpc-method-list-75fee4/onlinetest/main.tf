provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for the tencentcloud_cetcd_rpc_method_list data source
# (DescribeRPCMethodList, cetcd v20220325).
#
# Schema authority (assess conclusion / provider schema):
#   Required inputs : instance_id (string), pod_name (string)
#   Computed output : id (string, random token from fwHelper.BuildToken()),
#                     method_list (list of object { name (string) })
#
# DescribeRPCMethodList is a pure read query: it creates/destroys nothing on
# the cloud. The dependency etcd instance and pod are injected via
# `instance_id` / `pod_name` (dependency form); the provider build of this
# task exposes no etcd instance resource, so they cannot be self-created.
# The guard resource below only enforces that both dependency ids are filled
# before plan/apply (terraform_data is a built-in local resource, zero cost,
# fully destroyable).

resource "terraform_data" "dependency_guard" {
  input = "${var.instance_id}/${var.pod_name}"

  lifecycle {
    precondition {
      condition     = var.instance_id != ""
      error_message = "instance_id must be filled in the dependency form: DescribeRPCMethodList requires an existing etcd instance id (etcd-xxxxxxxx)."
    }

    precondition {
      condition     = var.pod_name != ""
      error_message = "pod_name must be filled in the dependency form: DescribeRPCMethodList requires the pod name of the dependency etcd instance (e.g. etcd-xxxxxxxx-etcd-0)."
    }
  }
}

data "tencentcloud_cetcd_rpc_method_list" "method_list" {
  instance_id = var.instance_id
  pod_name    = var.pod_name
}

output "rpc_method_list_id" {
  value = data.tencentcloud_cetcd_rpc_method_list.method_list.id
}

output "rpc_method_list_names" {
  value = [for item in data.tencentcloud_cetcd_rpc_method_list.method_list.method_list : item.name]
}

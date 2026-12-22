provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `instance_id` is a Required argument of
# tencentcloud_cetcd_rpc_method_list (DescribeRPCMethodList.InstanceId, Required).
#
# Verified from the command line because a missing Required argument is a
# Terraform core configuration error that `expect_failures` cannot capture:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
data "tencentcloud_cetcd_rpc_method_list" "single" {
  # instance_id intentionally omitted.
  pod_name = "etcd-mock1234-etcd-0"
}

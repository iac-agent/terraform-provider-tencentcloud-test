# Negative schema case: the Required argument `resource_group_id` is
# intentionally omitted. `terraform validate` must fail with
# "Missing required argument".
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

data "tencentcloud_tione_billing_resource_group_attached_workspaces" "neg" {
  ti_project_id = "ti-mock-project-0001"
}

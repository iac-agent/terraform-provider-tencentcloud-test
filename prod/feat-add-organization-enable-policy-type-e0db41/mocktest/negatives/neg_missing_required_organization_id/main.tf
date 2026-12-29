provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

resource "tencentcloud_organization_enable_policy_type" "missing_organization_id" {
  policy_type = "SERVICE_CONTROL_POLICY"
}

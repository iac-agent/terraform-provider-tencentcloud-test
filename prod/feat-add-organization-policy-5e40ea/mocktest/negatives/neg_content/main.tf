provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing Required argument: content (CreatePolicy.Content, Required in the
# authoritative data). Expected: non-zero exit and "Missing required argument".
resource "tencentcloud_organization_policy" "neg" {
  name = "tf-mock-policy-neg"
  type = "SERVICE_CONTROL_POLICY"
}

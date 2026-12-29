provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing Required argument: name (CreatePolicy.Name, Required in the
# authoritative data). Expected: non-zero exit and "Missing required argument".
resource "tencentcloud_organization_policy" "neg" {
  content = "{\"version\":\"2.0\",\"statement\":[]}"
  type    = "SERVICE_CONTROL_POLICY"
}

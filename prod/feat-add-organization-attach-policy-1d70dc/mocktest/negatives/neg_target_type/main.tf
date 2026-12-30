provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing Required argument: target_type (AttachPolicy.TargetType, Required in
# the authoritative data). Expected: non-zero exit and "Missing required argument".
resource "tencentcloud_organization_attach_policy" "neg" {
  policy_id = 3000001
  target_id = 100000000001
}

provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing Required argument: target_id (AttachPolicy.TargetId, Required in the
# authoritative data). Expected: non-zero exit and "Missing required argument".
resource "tencentcloud_organization_attach_policy" "neg" {
  policy_id   = 3000001
  target_type = "MEMBER"
}

provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for the tencentcloud_antiddos_protection resource
# (CreateProtection / DescribeProtections / ModifyProtection / DeleteProtection,
# antiddos 2025-09-03). The state id is the ProtectionId returned by
# CreateProtection and every attribute is read back through DescribeProtections.
#
# Two protection instances are created by this test only:
#   - .basic  only the Required attribute `name`; protection_level and tags stay
#             unset, so the Optional attributes are exercised as absent.
#   - .tagged name + protection_level + one tag entry (every writable attribute).
#
# `tags` requires the tag pair to exist in the tag console first, so
# tencentcloud_tag.owner creates it and is destroyed together with the
# protection instances (destroy order follows depends_on).
#
# `terraform test` destroys everything it created at the end of the run. No
# pre-existing resource is referenced, modified or deleted.

resource "tencentcloud_tag" "owner" {
  tag_key   = var.protection_tag_key
  tag_value = var.protection_tag_value
}

resource "tencentcloud_antiddos_protection" "basic" {
  name = "${var.protection_name_prefix}-basic"
}

resource "tencentcloud_antiddos_protection" "tagged" {
  name             = "${var.protection_name_prefix}-tagged"
  protection_level = var.protection_level

  tags = [
    {
      tag_key   = var.protection_tag_key
      tag_value = var.protection_tag_value
    },
  ]

  depends_on = [tencentcloud_tag.owner]
}

output "basic_id" {
  value = tencentcloud_antiddos_protection.basic.id
}

output "tagged_id" {
  value = tencentcloud_antiddos_protection.tagged.id
}

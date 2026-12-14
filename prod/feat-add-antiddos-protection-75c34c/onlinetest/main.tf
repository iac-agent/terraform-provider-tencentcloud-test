provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for the tencentcloud_antiddos_protection resource
# (CreateProtection / DescribeProtections / ModifyProtection / DeleteProtection,
# antiddos 2025-09-03, terraform-plugin-framework implementation).
#
#   create -> CreateProtection, the returned ProtectionId becomes the state id
#   read   -> DescribeProtections filtered by ProtectionId; name /
#             protection_level / tags are refreshed from the cloud answer
#   update -> ModifyProtection, and only `name` is covered by it (in place);
#             `protection_level` and `tags` are RequiresReplace
#   delete -> DeleteProtection
#
# `tags` cannot be arbitrary strings: the tag pair has to exist in the tag
# console before CreateProtection accepts it. Therefore the pair is created by
# this test through tencentcloud_tag (destroyed together with the protection
# instance, reverse order thanks to depends_on), so the test stays
# self-contained and never references a pre-existing tag or protection instance.
#
# Everything created here is destroyed at the end of `terraform test`.

locals {
  # Fixed suffix so the protection instance created by this test can never
  # collide with an existing instance of the executing main account (instance
  # names must be unique per main account).
  suffix = "-tfagentflow"

  protection_name = "${var.protection_name_prefix}${local.suffix}"
}

# The tag pair passed to CreateProtection, created by this test only.
resource "tencentcloud_tag" "owner" {
  tag_key   = var.protection_tag_key
  tag_value = var.protection_tag_value
}

# Full configuration: name + protection_level + tags, i.e. every writable
# attribute of the resource.
resource "tencentcloud_antiddos_protection" "example" {
  name             = local.protection_name
  protection_level = var.protection_level

  tags = [
    {
      tag_key   = var.protection_tag_key
      tag_value = var.protection_tag_value
    },
  ]

  # CreateProtection only accepts tag pairs that already exist; the tag is
  # created first and destroyed last.
  depends_on = [tencentcloud_tag.owner]
}

output "protection_id" {
  value = tencentcloud_antiddos_protection.example.id
}

output "protection_name" {
  value = tencentcloud_antiddos_protection.example.name
}

output "protection_level" {
  value = tencentcloud_antiddos_protection.example.protection_level
}

output "tag_pair" {
  value = "${tencentcloud_tag.owner.tag_key}=${tencentcloud_tag.owner.tag_value}"
}

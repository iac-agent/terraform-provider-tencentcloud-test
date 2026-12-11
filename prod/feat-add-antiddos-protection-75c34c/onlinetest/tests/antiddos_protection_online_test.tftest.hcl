# Online tests for the tencentcloud_antiddos_protection resource
# (CreateProtection / DescribeProtections / ModifyProtection / DeleteProtection,
# antiddos 2025-09-03).
#
# No override_resource / mock values are used: every run applies against the
# real cloud API and the assertions check the actual DescribeProtections read
# back (state id = ProtectionId returned by CreateProtection, name,
# protection_level, tags). `terraform test` destroys the two protection
# instances and the helper tag at the end of the run, so nothing is left behind;
# no pre-existing resource is referenced.

# Create + Read, minimal configuration: only the Required attribute `name`; the
# Optional protection_level and tags stay unset.
run "create_basic_protection" {
  command = apply

  assert {
    condition     = can(regex("^.+$", tencentcloud_antiddos_protection.basic.id))
    error_message = "id should be the non-empty ProtectionId returned by CreateProtection"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.basic.name == "${var.protection_name_prefix}-basic"
    error_message = "name should be the configured protection instance name read back from DescribeProtections"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.basic.protection_level == null
    error_message = "protection_level should stay null when it is not configured"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.basic.tags == null
    error_message = "tags should stay null when they are not configured"
  }
}

# Create + Read, full configuration: name + protection_level + one tag entry.
# The tag pair is created first through tencentcloud_tag because CreateProtection
# only accepts tags that already exist in the tag console.
run "create_tagged_protection" {
  command = apply

  assert {
    condition     = can(regex("^.+$", tencentcloud_antiddos_protection.tagged.id))
    error_message = "id should be the non-empty ProtectionId returned by CreateProtection"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.tagged.name == "${var.protection_name_prefix}-tagged"
    error_message = "name should be the configured protection instance name read back from DescribeProtections"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.tagged.protection_level == var.protection_level
    error_message = "protection_level should be the configured level"
  }

  assert {
    condition     = length(tencentcloud_antiddos_protection.tagged.tags) == 1 && tencentcloud_antiddos_protection.tagged.tags[0].tag_key == var.protection_tag_key && tencentcloud_antiddos_protection.tagged.tags[0].tag_value == var.protection_tag_value
    error_message = "tags should hold the single configured tag entry read back from DescribeProtections"
  }
}

# Update: `name` is the only attribute covered by ModifyProtection (in-place);
# protection_level and tags are RequiresReplace. Renaming both instances must
# therefore keep the same ProtectionIds and preserve the other attributes.
run "rename_protections" {
  command = apply

  variables {
    protection_name_prefix = "${var.protection_name_prefix}-renamed"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.basic.name == "${var.protection_name_prefix}-renamed-basic"
    error_message = "the basic protection instance name should be updated through ModifyProtection and read back from the cloud"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.tagged.name == "${var.protection_name_prefix}-renamed-tagged"
    error_message = "the tagged protection instance name should be updated through ModifyProtection and read back from the cloud"
  }

  assert {
    condition     = can(regex("^.+$", tencentcloud_antiddos_protection.basic.id)) && can(regex("^.+$", tencentcloud_antiddos_protection.tagged.id))
    error_message = "renaming is an in-place update, so both protection instances must still expose their ProtectionId"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.tagged.protection_level == var.protection_level
    error_message = "protection_level should be preserved across the in-place rename"
  }

  assert {
    condition     = length(tencentcloud_antiddos_protection.tagged.tags) == 1 && tencentcloud_antiddos_protection.tagged.tags[0].tag_value == var.protection_tag_value
    error_message = "tags should be preserved across the in-place rename"
  }

  assert {
    condition     = tencentcloud_antiddos_protection.basic.protection_level == null && tencentcloud_antiddos_protection.basic.tags == null
    error_message = "the unset Optional attributes of the basic instance should stay null after the rename"
  }

  assert {
    condition     = output.basic_id == tencentcloud_antiddos_protection.basic.id && output.tagged_id == tencentcloud_antiddos_protection.tagged.id
    error_message = "outputs should expose the protection instance ids of both resources"
  }
}

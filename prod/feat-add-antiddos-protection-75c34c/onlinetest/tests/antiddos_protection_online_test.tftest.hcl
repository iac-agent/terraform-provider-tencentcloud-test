# Online tests for the tencentcloud_antiddos_protection resource
# (CreateProtection / DescribeProtections / ModifyProtection / DeleteProtection,
# antiddos 2025-09-03).
#
# No override_resource / mock values are used: every run block applies against
# the real cloud API and the assertions check the actual DescribeProtections
# read-back (state id = ProtectionId returned by CreateProtection, name,
# protection_level, tags).
#
# `terraform test` destroys the protection instance and the helper tag created
# here at the end of the run, so nothing is left behind; no pre-existing
# resource is referenced.
#
# Covered paths:
#   run 1 - Create + Read; name / protection_level / tags read back
#   run 2 - Update; only `name` is covered by ModifyProtection (in place,
#           ProtectionId kept), while protection_level / tags must be preserved
#           (they are RequiresReplace and are not touched by this run)

# Create + Read: the whole writable surface of the resource is configured
# (name + protection_level + one tag entry) and read back from the cloud.
run "create_antiddos_protection" {
  command = apply

  # --- identity: the ProtectionId returned by CreateProtection ---
  assert {
    condition     = can(regex("^.+$", tencentcloud_antiddos_protection.example.id))
    error_message = "id should be the non-empty ProtectionId returned by CreateProtection, got: ${tencentcloud_antiddos_protection.example.id}"
  }

  assert {
    condition     = output.protection_id == tencentcloud_antiddos_protection.example.id
    error_message = "the output should expose the ProtectionId of the protection instance"
  }

  # --- name (Required, in-place updatable): read back from DescribeProtections ---
  assert {
    condition     = tencentcloud_antiddos_protection.example.name == "${var.protection_name_prefix}-tfagentflow"
    error_message = "name should be the configured protection instance name read back from DescribeProtections, got: ${tencentcloud_antiddos_protection.example.name}"
  }

  assert {
    condition     = output.protection_name == tencentcloud_antiddos_protection.example.name
    error_message = "the output should expose the protection instance name read back from the cloud"
  }

  # --- protection_level (Optional + Computed, RequiresReplace): the cloud
  # value must be the configured one ---
  assert {
    condition     = tencentcloud_antiddos_protection.example.protection_level == var.protection_level
    error_message = "protection_level should be the configured level, got: ${tencentcloud_antiddos_protection.example.protection_level}"
  }

  assert {
    condition     = output.protection_level == var.protection_level
    error_message = "the output should expose the configured protection_level"
  }

  # --- tags (Optional, RequiresReplace): the single configured pair is read
  # back from DescribeProtections ---
  assert {
    condition     = length(tencentcloud_antiddos_protection.example.tags) == 1
    error_message = "tags should hold exactly the single configured tag entry, got: ${jsonencode(tencentcloud_antiddos_protection.example.tags)}"
  }

  assert {
    condition     = length(tencentcloud_antiddos_protection.example.tags) == 1 && tencentcloud_antiddos_protection.example.tags[0].tag_key == var.protection_tag_key && tencentcloud_antiddos_protection.example.tags[0].tag_value == var.protection_tag_value
    error_message = "tags[0] should keep the configured tag_key / tag_value read back from the cloud, got: ${jsonencode(tencentcloud_antiddos_protection.example.tags)}"
  }

  # --- the helper tag really is the pair created by this test ---
  assert {
    condition     = output.tag_pair == "${var.protection_tag_key}=${var.protection_tag_value}"
    error_message = "the helper tencentcloud_tag should hold the configured tag key/value pair"
  }
}

# Update: `name` is the only attribute covered by ModifyProtection (in-place);
# protection_level and tags are RequiresReplace and stay untouched, so the same
# ProtectionId must survive the rename.
run "update_antiddos_protection_name" {
  command = apply

  variables {
    protection_name_prefix = "${var.protection_name_prefix}-renamed"
  }

  # --- in-place update: the id is carried over from the previous run, which
  # would not hold if `name` forced a recreation ---
  assert {
    condition     = tencentcloud_antiddos_protection.example.id == run.create_antiddos_protection.protection_id
    error_message = "renaming is an in-place update through ModifyProtection, so the ProtectionId must stay the same (was ${run.create_antiddos_protection.protection_id}, now ${tencentcloud_antiddos_protection.example.id})"
  }

  # --- the new name is read back from DescribeProtections ---
  assert {
    condition     = tencentcloud_antiddos_protection.example.name == "${var.protection_name_prefix}-renamed-tfagentflow"
    error_message = "name should be updated through ModifyProtection and read back from the cloud, got: ${tencentcloud_antiddos_protection.example.name}"
  }

  assert {
    condition     = output.protection_name == tencentcloud_antiddos_protection.example.name
    error_message = "the output should expose the renamed protection instance name"
  }

  # --- RequiresReplace attributes are preserved across the rename ---
  assert {
    condition     = tencentcloud_antiddos_protection.example.protection_level == var.protection_level
    error_message = "protection_level should be preserved across the in-place rename, got: ${tencentcloud_antiddos_protection.example.protection_level}"
  }

  assert {
    condition     = length(tencentcloud_antiddos_protection.example.tags) == 1 && tencentcloud_antiddos_protection.example.tags[0].tag_key == var.protection_tag_key && tencentcloud_antiddos_protection.example.tags[0].tag_value == var.protection_tag_value
    error_message = "tags should be preserved across the in-place rename, got: ${jsonencode(tencentcloud_antiddos_protection.example.tags)}"
  }
}

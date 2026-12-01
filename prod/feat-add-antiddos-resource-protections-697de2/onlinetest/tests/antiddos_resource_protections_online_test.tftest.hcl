# Online tests for tencentcloud_antiddos_resource_protections (config subtype,
# antiddos v2025-09-03).
#
# No override_resource / mock values here: every run applies against the real
# cloud API and the assertions check the real DescribeDDoSProtectionPolicy
# read-back of the protection instance supplied through var.protection_id.
#   create / update -> ModifyDDoSProtectionPolicy
#   read            -> DescribeDDoSProtectionPolicy
#   delete          -> state-only (the policy lives and dies with its protection
#                      instance), so `terraform test` leaves no residue and
#                      deletes nothing in the account.
#
# The configured sub-policies are deliberately the most conservative ones
# (single `drop` entry on a reserved documentation CIDR, all protocols `off`,
# every connection limit 0 / empty-connection check `off`); only
# default_protection.sensitivity_level changes network handling and it is
# flipped back and forth by the update run.

# Create: the whole policy is written through ModifyDDoSProtectionPolicy and
# read back through DescribeDDoSProtectionPolicy.
run "apply_protection_policy" {
  command = apply

  # The state id IS the protection_id locator.
  assert {
    condition     = length(tencentcloud_antiddos_resource_protections.policy.id) > 0
    error_message = "the policy id should not be empty after create, got: ${tencentcloud_antiddos_resource_protections.policy.id}"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.policy.id == tencentcloud_antiddos_resource_protections.policy.protection_id
    error_message = "the id should be the protection_id locator, got id=${tencentcloud_antiddos_resource_protections.policy.id} protection_id=${tencentcloud_antiddos_resource_protections.policy.protection_id}"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.policy.protection_id == var.protection_id
    error_message = "protection_id should keep the configured protection instance, got: ${tencentcloud_antiddos_resource_protections.policy.protection_id}"
  }

  # default_protection comes back from the cloud read-back with the written
  # sensitivity level.
  assert {
    condition     = tencentcloud_antiddos_resource_protections.policy.protection_policy.default_protection.sensitivity_level == var.sensitivity_level
    error_message = "default_protection.sensitivity_level should be the configured value read back from the cloud, got: ${tencentcloud_antiddos_resource_protections.policy.protection_policy.default_protection.sensitivity_level}"
  }

  # The single blocklist rule is read back with its action and CIDR.
  assert {
    condition     = length(tencentcloud_antiddos_resource_protections.policy.protection_policy.ip_acl_rules.rules) == 1
    error_message = "ip_acl_rules should hold the single configured rule after the read-back, got: ${jsonencode(tencentcloud_antiddos_resource_protections.policy.protection_policy.ip_acl_rules)}"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.policy.protection_policy.ip_acl_rules.rules[0].action == "drop"
    error_message = "the ip_acl_rules entry should be read back with action `drop`, got: ${tencentcloud_antiddos_resource_protections.policy.protection_policy.ip_acl_rules.rules[0].action}"
  }

  assert {
    condition     = length(tencentcloud_antiddos_resource_protections.policy.protection_policy.ip_acl_rules.rules[0].ips) == 1 && tencentcloud_antiddos_resource_protections.policy.protection_policy.ip_acl_rules.rules[0].ips[0] == var.ip_acl_drop_cidr
    error_message = "the ip_acl_rules entry should be read back with the configured CIDR, got: ${jsonencode(tencentcloud_antiddos_resource_protections.policy.protection_policy.ip_acl_rules.rules[0].ips)}"
  }

  # protocol_blocking: nothing is blocked, exactly as configured.
  assert {
    condition     = tencentcloud_antiddos_resource_protections.policy.protection_policy.protocol_blocking.tcp_protocol == "off" && tencentcloud_antiddos_resource_protections.policy.protection_policy.protocol_blocking.udp_protocol == "off"
    error_message = "protocol_blocking tcp/udp should be `off` after the read-back, got: ${jsonencode(tencentcloud_antiddos_resource_protections.policy.protection_policy.protocol_blocking)}"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.policy.protection_policy.protocol_blocking.icmp_protocol == "off" && tencentcloud_antiddos_resource_protections.policy.protection_policy.protocol_blocking.other_protocol == "off"
    error_message = "protocol_blocking icmp/other should be `off` after the read-back, got: ${jsonencode(tencentcloud_antiddos_resource_protections.policy.protection_policy.protocol_blocking)}"
  }

  # connection_protection: every limit disabled (0) and the empty connection
  # check off — the API documents 0 as "no limit".
  assert {
    condition     = tencentcloud_antiddos_resource_protections.policy.protection_policy.connection_protection.source_ip_new_connection_limit == 0 && tencentcloud_antiddos_resource_protections.policy.protection_policy.connection_protection.source_ip_concurrent_connection_limit == 0
    error_message = "source IP connection limits should be 0 (disabled) after the read-back, got: ${jsonencode(tencentcloud_antiddos_resource_protections.policy.protection_policy.connection_protection)}"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.policy.protection_policy.connection_protection.destination_ip_new_connection_limit == 0 && tencentcloud_antiddos_resource_protections.policy.protection_policy.connection_protection.destination_ip_concurrent_connection_limit == 0
    error_message = "destination IP connection limits should be 0 (disabled) after the read-back, got: ${jsonencode(tencentcloud_antiddos_resource_protections.policy.protection_policy.connection_protection)}"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.policy.protection_policy.connection_protection.abnormal_connection_limit.abnormal_connect_threshold == 0 && tencentcloud_antiddos_resource_protections.policy.protection_policy.connection_protection.abnormal_connection_limit.abnormal_connect_condition.empty_connection == "off"
    error_message = "the abnormal connection limit should be 0 with empty connection protection `off`, got: ${jsonencode(tencentcloud_antiddos_resource_protections.policy.protection_policy.connection_protection.abnormal_connection_limit)}"
  }

  assert {
    condition     = output.protection_policy_id == tencentcloud_antiddos_resource_protections.policy.id && output.sensitivity_level_in_state == var.sensitivity_level
    error_message = "the outputs should expose the policy id and the sensitivity level held in state"
  }
}

# Update: only default_protection.sensitivity_level changes, so the provider
# must take the in-place ModifyDDoSProtectionPolicy path and keep the same state
# id. All the other configured sub-policies must survive the update.
run "update_sensitivity_level" {
  command = apply

  variables {
    sensitivity_level = var.sensitivity_level_updated
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.policy.protection_policy.default_protection.sensitivity_level == var.sensitivity_level_updated
    error_message = "default_protection.sensitivity_level should be updated through ModifyDDoSProtectionPolicy and read back from the cloud, got: ${tencentcloud_antiddos_resource_protections.policy.protection_policy.default_protection.sensitivity_level}"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.policy.id == var.protection_id && tencentcloud_antiddos_resource_protections.policy.protection_id == var.protection_id
    error_message = "changing the policy in place must keep the protection instance as the state id, got id=${tencentcloud_antiddos_resource_protections.policy.id}"
  }

  assert {
    condition     = length(tencentcloud_antiddos_resource_protections.policy.protection_policy.ip_acl_rules.rules) == 1 && tencentcloud_antiddos_resource_protections.policy.protection_policy.ip_acl_rules.rules[0].ips[0] == var.ip_acl_drop_cidr
    error_message = "the ip_acl_rules blocklist entry should be preserved across the in-place update, got: ${jsonencode(tencentcloud_antiddos_resource_protections.policy.protection_policy.ip_acl_rules)}"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.policy.protection_policy.protocol_blocking.tcp_protocol == "off" && tencentcloud_antiddos_resource_protections.policy.protection_policy.connection_protection.source_ip_new_connection_limit == 0
    error_message = "protocol_blocking and connection_protection should be preserved across the in-place update, got: ${jsonencode(tencentcloud_antiddos_resource_protections.policy.protection_policy)}"
  }

  assert {
    condition     = output.sensitivity_level_in_state == var.sensitivity_level_updated
    error_message = "the sensitivity output should follow the updated state, got: ${output.sensitivity_level_in_state}"
  }
}

# Refresh: an unchanged configuration re-applies the same policy through
# ModifyDDoSProtectionPolicy and re-reads it through
# DescribeDDoSProtectionPolicy — a mapping error on either side of the read-back
# would flip the state and fail these assertions.
run "refresh_protection_policy" {
  command = apply

  variables {
    sensitivity_level = var.sensitivity_level_updated
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.policy.id == var.protection_id
    error_message = "the protection instance should still be the state id after the refresh, got: ${tencentcloud_antiddos_resource_protections.policy.id}"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.policy.protection_policy.default_protection.sensitivity_level == var.sensitivity_level_updated
    error_message = "the refreshed policy should keep the updated sensitivity level, got: ${tencentcloud_antiddos_resource_protections.policy.protection_policy.default_protection.sensitivity_level}"
  }

  assert {
    condition     = length(tencentcloud_antiddos_resource_protections.policy.protection_policy.ip_acl_rules.rules) == 1 && tencentcloud_antiddos_resource_protections.policy.protection_policy.ip_acl_rules.rules[0].action == "drop"
    error_message = "the refreshed policy should still hold the single blocklist rule, got: ${jsonencode(tencentcloud_antiddos_resource_protections.policy.protection_policy.ip_acl_rules)}"
  }
}

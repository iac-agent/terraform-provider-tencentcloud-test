provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_antiddos_resource_protections is a config resource: the state id
# IS the protection_id locator, and the whole DDoS protection policy hangs off an
# existing Anti-DDoS protection instance.
#   create / update -> ModifyDDoSProtectionPolicy(ProtectionId, ProtectionPolicy)
#   read            -> DescribeDDoSProtectionPolicy(ProtectionId)
#   delete          -> state-only; the cloud-side configuration lives and dies
#                      with its protection instance
# The protection instance is supplied by the caller on purpose (the provider ships
# no protection-instance resource in this build), so the test creates nothing in
# the account and `terraform test` leaves no residue behind.
#
# Every rule list below holds exactly ONE rule: ModifyDDoSProtectionPolicy
# replaces the rule list it receives, so a single-element list is both the
# smallest legal input and directly assertable against the
# DescribeDDoSProtectionPolicy read-back.
#
# The declared values are intentionally the most conservative ones available:
#   - ip_acl_rules: one `drop` blocklist entry pointing at a reserved
#     documentation range (var.ip_acl_drop_cidr), so no real traffic is dropped.
#   - protocol_blocking: everything `off` (no protocol is blocked).
#   - connection_protection: all limits 0 / empty connection protection `off`,
#     which the API documents as "limit disabled".
# Only default_protection.sensitivity_level is meant to change traffic handling,
# and it is the attribute the update run flips.
#
# Sub-policies left out of protection_policy (port_acl_rules / speed_limit_rules /
# packet_filter_rules / geo_blocking / traffic_signature) are not sent to the API,
# so the cloud keeps their current value; they are Optional+Computed and surface
# in state from the read-back.
resource "tencentcloud_antiddos_resource_protections" "policy" {
  protection_id = var.protection_id

  protection_policy = {
    default_protection = {
      sensitivity_level = var.sensitivity_level
    }

    ip_acl_rules = {
      rules = [
        {
          action = "drop"
          ips    = [var.ip_acl_drop_cidr]
        }
      ]
    }

    protocol_blocking = {
      tcp_protocol   = "off"
      udp_protocol   = "off"
      icmp_protocol  = "off"
      other_protocol = "off"
    }

    connection_protection = {
      source_ip_new_connection_limit             = 0
      source_ip_concurrent_connection_limit      = 0
      destination_ip_new_connection_limit        = 0
      destination_ip_concurrent_connection_limit = 0

      abnormal_connection_limit = {
        abnormal_connect_threshold = 0
        abnormal_connect_condition = {
          syn_ratio_threshold = 0
          syn_count_threshold = 0
          connect_timeout     = 0
          empty_connection    = "off"
        }
      }
    }
  }
}

output "protection_policy_id" {
  value = tencentcloud_antiddos_resource_protections.policy.id
}

output "sensitivity_level_in_state" {
  value = tencentcloud_antiddos_resource_protections.policy.protection_policy.default_protection.sensitivity_level
}

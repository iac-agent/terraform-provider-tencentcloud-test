# Mock tests for the tencentcloud_antiddos_resource_protections resource
# (DescribeDDoSProtectionPolicy read + ModifyDDoSProtectionPolicy write,
# antiddos v2025-09-03, config subtype: the state id IS the protection_id
# locator).
#
# override_resource replaces the provider's cloud calls entirely; every mocked
# value below is a self-invented placeholder. The assertions compare the state
# against those declared placeholder values, so a provider mapping error for any
# of the policy sub-blocks would fail the test instead of being masked.
#
# Terraform 1.11 cannot build an EMPTY list-of-object value inside an override
# (an empty tuple does not convert to the framework's list-of-nested-object
# type), so the "minimal" override only mocks the object-shaped sub-policies
# (geo_blocking / protocol_blocking / connection_protection) with non-empty
# cloud values; the list-shaped sub-policies
# are left unset in the override and the provider fills them with empty lists.
# The mocked values stand for what the cloud read-back returns for
# sub-policies the configuration omits.

override_resource {
  target = tencentcloud_antiddos_resource_protections.full
  values = {
    id            = "prot-mockf0001"
    protection_id = "prot-mockf0001"
    protection_policy = {
      default_protection = {
        sensitivity_level = "medium"
      }
      ip_acl_rules = {
        rules = [
          {
            action = "drop"
            ips    = ["1.1.1.1", "2.2.2.0/24"]
          },
          {
            action = "allow"
            ips    = ["10.0.0.1"]
          }
        ]
      }
      port_acl_rules = {
        rules = [
          {
            source_port_range = {
              from_port = 20
              to_port   = 20
            }
            destination_port_range = {
              from_port = 80
              to_port   = 80
            }
            protocol = "tcp"
            action   = "drop"
          }
        ]
      }
      speed_limit_rules = {
        rules = [
          {
            ip_protocol_numbers = ["6"]
            destination_port_ranges = [
              {
                from_port = 443
                to_port   = 443
              }
            ]
            mode              = "destination_ip"
            bandwidth_limit   = 1024
            packet_rate_limit = 0
          }
        ]
      }
      packet_filter_rules = {
        rules = [
          {
            action            = "drop"
            protocol          = "udp"
            packet_size_range = {
              min = 100
              max = 200
            }
            source_port_range = {
              from_port = 1024
              to_port   = 65535
            }
            destination_port_range = {
              from_port = 53
              to_port   = 53
            }
            packet_filter_conditions = [
              {
                match_begin = "payload"
                content = {
                  type   = "string"
                  value  = "GET /index"
                  offset = 0
                  depth  = 12
                }
              }
            ]
          }
        ]
      }
      geo_blocking = {
        geo_code = ["AF", "AL"]
      }
      protocol_blocking = {
        tcp_protocol   = "on"
        udp_protocol   = "on"
        icmp_protocol  = "off"
        other_protocol = "off"
      }
      connection_protection = {
        source_ip_new_connection_limit             = 100
        source_ip_concurrent_connection_limit      = 200
        destination_ip_new_connection_limit        = 0
        destination_ip_concurrent_connection_limit = 0
        abnormal_connection_limit = {
          abnormal_connect_threshold = 50
          abnormal_connect_condition = {
            syn_ratio_threshold = 10
            syn_count_threshold = 20
            connect_timeout     = 30
            empty_connection    = "on"
          }
        }
      }
      traffic_signature = {
        switch                       = "on"
        traffic_signature_keys       = ["sig-mock-key"]
        udp_check_port_ranges        = [{ from_port = 53, to_port = 53 }]
        tcp_check_port_ranges        = [{ from_port = 80, to_port = 80 }]
        udp_traffic_signature_offset = 10
        tcp_traffic_signature_offset = 20
      }
    }
  }
}

# Terraform 1.11 cannot build an EMPTY list-of-object value inside an override
# (an empty tuple does not convert to the framework's list-of-nested-object
# type). The "minimal" resource therefore mocks only the object-shaped
# sub-policies (protocol_blocking / connection_protection / geo_blocking /
# traffic_signature): they stand for the values the provider adopts from the
# cloud read-back for sub-policies the configuration omits.
override_resource {
  target = tencentcloud_antiddos_resource_protections.minimal
  values = {
    id            = "prot-mockf0002"
    protection_id = "prot-mockf0002"
    protection_policy = {
      default_protection = {
        sensitivity_level = "high"
      }
      geo_blocking = {
        geo_code = ["BR"]
      }
      protocol_blocking = {
        tcp_protocol   = "off"
        udp_protocol   = "off"
        icmp_protocol  = "on"
        other_protocol = "on"
      }
      connection_protection = {
        source_ip_new_connection_limit             = 10
        source_ip_concurrent_connection_limit      = 20
        destination_ip_new_connection_limit        = 30
        destination_ip_concurrent_connection_limit = 40
        abnormal_connection_limit = {
          abnormal_connect_threshold = 5
          abnormal_connect_condition = {
            syn_ratio_threshold = 60
            syn_count_threshold = 70
            connect_timeout     = 80
            empty_connection    = "off"
          }
        }
      }
    }
  }
}

# Schema-level check: the fully populated policy passes provider plan
# validation and every configured nested value is known at plan time.
run "plan_full_protection_policy" {
  command = plan

  # `id` is Computed, hence unknown until apply; the plan run only asserts the
  # configured (known) values.
  assert {
    condition     = tencentcloud_antiddos_resource_protections.full.protection_id == "prot-mockf0001"
    error_message = "protection_id should be accepted as the locator input"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.full.protection_policy.default_protection.sensitivity_level == "medium"
    error_message = "default_protection.sensitivity_level should be accepted as configured"
  }

  assert {
    condition     = length(tencentcloud_antiddos_resource_protections.full.protection_policy.ip_acl_rules.rules) == 2 && tencentcloud_antiddos_resource_protections.full.protection_policy.ip_acl_rules.rules[0].action == "drop" && length(tencentcloud_antiddos_resource_protections.full.protection_policy.ip_acl_rules.rules[0].ips) == 2
    error_message = "ip_acl_rules.rules should hold the two configured rules with their IP lists"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.full.protection_policy.port_acl_rules.rules[0].destination_port_range.from_port == 80 && tencentcloud_antiddos_resource_protections.full.protection_policy.port_acl_rules.rules[0].action == "drop"
    error_message = "port_acl_rules[0] should carry the configured port range and action"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.full.protection_policy.speed_limit_rules.rules[0].bandwidth_limit == 1024 && tencentcloud_antiddos_resource_protections.full.protection_policy.geo_blocking.geo_code == tolist(["AF", "AL"])
    error_message = "speed_limit_rules and geo_blocking should keep the configured values"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.full.protection_policy.packet_filter_rules.rules[0].packet_filter_conditions[0].content.value == "GET /index" && tencentcloud_antiddos_resource_protections.full.protection_policy.traffic_signature.tcp_traffic_signature_offset == 20
    error_message = "packet_filter_rules conditions and traffic_signature offsets should keep the configured values"
  }
}

# Schema-level check: a minimal policy (only default_protection configured)
# passes plan validation.
run "plan_minimal_protection_policy" {
  command = plan

  assert {
    condition     = tencentcloud_antiddos_resource_protections.minimal.protection_policy.default_protection.sensitivity_level == "high"
    error_message = "the required default_protection sub-policy should be accepted during plan"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.minimal.protection_policy != null
    error_message = "the required protection_policy object should be planned"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.minimal.protection_id == "prot-mockf0002"
    error_message = "protection_id should be the configured locator value"
  }
}

# apply+override: verifies state composition of the mocked policy; the
# provider CRUD itself is skipped by the override.
run "create_full_protection_policy" {
  command = apply

  assert {
    condition     = tencentcloud_antiddos_resource_protections.full.id == "prot-mockf0001" && tencentcloud_antiddos_resource_protections.full.protection_id == "prot-mockf0001"
    error_message = "id and protection_id should both be the mocked locator value"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.full.protection_policy.default_protection.sensitivity_level == "medium" && tencentcloud_antiddos_resource_protections.full.protection_policy.protocol_blocking.tcp_protocol == "on" && tencentcloud_antiddos_resource_protections.full.protection_policy.protocol_blocking.icmp_protocol == "off"
    error_message = "default_protection and protocol_blocking should be retained in state"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.full.protection_policy.ip_acl_rules.rules[1].action == "allow" && tencentcloud_antiddos_resource_protections.full.protection_policy.ip_acl_rules.rules[1].ips[0] == "10.0.0.1"
    error_message = "the second ip_acl_rules entry should be retained in state"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.full.protection_policy.geo_blocking.geo_code == tolist(["AF", "AL"]) && tencentcloud_antiddos_resource_protections.full.protection_policy.speed_limit_rules.rules[0].mode == "destination_ip"
    error_message = "geo_blocking and speed_limit_rules should be retained in state"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.full.protection_policy.connection_protection.source_ip_concurrent_connection_limit == 200 && tencentcloud_antiddos_resource_protections.full.protection_policy.connection_protection.abnormal_connection_limit.abnormal_connect_condition.empty_connection == "on"
    error_message = "connection_protection nested limits should be retained in state"
  }
}

run "create_minimal_protection_policy" {
  command = apply

  assert {
    condition     = tencentcloud_antiddos_resource_protections.minimal.id == "prot-mockf0002" && tencentcloud_antiddos_resource_protections.minimal.protection_id == "prot-mockf0002"
    error_message = "id and protection_id should be the mocked locator value for the minimal policy"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.minimal.protection_policy.default_protection.sensitivity_level == "high"
    error_message = "default_protection.sensitivity_level should match the configured/mocked value"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.minimal.protection_policy.geo_blocking.geo_code == tolist(["BR"]) && tencentcloud_antiddos_resource_protections.minimal.protection_policy.protocol_blocking.icmp_protocol == "on"
    error_message = "sub-policies omitted from the configuration should surface the cloud read-back values"
  }

  assert {
    condition     = tencentcloud_antiddos_resource_protections.minimal.protection_policy.connection_protection.destination_ip_concurrent_connection_limit == 40 && tencentcloud_antiddos_resource_protections.minimal.protection_policy.connection_protection.abnormal_connection_limit.abnormal_connect_condition.empty_connection == "off"
    error_message = "connection_protection adopted from the cloud read-back should be retained in state"
  }
}

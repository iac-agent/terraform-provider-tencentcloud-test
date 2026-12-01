provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full DDoS protection policy of a protection instance. Create and Update both
# call ModifyDDoSProtectionPolicy; Read calls DescribeDDoSProtectionPolicy.
# Every sub-policy (default_protection / ip_acl_rules / port_acl_rules /
# speed_limit_rules / packet_filter_rules / geo_blocking / protocol_blocking /
# connection_protection / traffic_signature) is configured here so the provider
# mapping of each nested block is exercised.
resource "tencentcloud_antiddos_resource_protections" "full" {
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

# Minimal policy: only the Required protection_policy object with the
# default_protection sub-policy. The other sub-policies are Optional+Computed
# and are adopted from the cloud read-back.
resource "tencentcloud_antiddos_resource_protections" "minimal" {
  protection_id = "prot-mockf0002"

  protection_policy = {
    default_protection = {
      sensitivity_level = "high"
    }
  }
}

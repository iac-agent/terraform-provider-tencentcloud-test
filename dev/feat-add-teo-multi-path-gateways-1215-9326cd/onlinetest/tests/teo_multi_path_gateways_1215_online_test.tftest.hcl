# Online tests for tencentcloud_teo_multi_path_gateways_1215
# (DescribeMultiPathGateways, TEO v2022-09-01).
#
# The data source is read-only and takes no override/mock: every assertion
# below is checked against the value returned by the real cloud API at apply
# time. To have a known cloud object to query, the case creates its own
# multi-path gateway (tencentcloud_teo_multi_path_gateway) inside the given
# site first, then reads it back through the data source.
#
# Covered here:
#   - Read (unfiltered): `id` random token non-empty, zone_id echoed back,
#     gateways list contains the freshly created gateway with its gateway_id /
#     gateway_name / gateway_type / gateway_port / status / region_id /
#     need_confirm / lines readable;
#   - Read (filters): gateway-type filter (only cloud returned) and keyword
#     filter (created gateway returned) are kept in state;
#   - Update + Read (second run): the gateway name is changed in place (name is
#     Optional and not ForceNew) and the data source observes the new name from
#     the cloud;
#   - Full destroyability: `terraform test` destroys the gateway at teardown;
#     the site supplied via var.zone_id is only a container.

run "read_multi_path_gateways_online" {
  command = apply

  # The state ids are random tokens generated at read time, never empty.
  assert {
    condition     = data.tencentcloud_teo_multi_path_gateways_1215.all_gateways.id != ""
    error_message = "id should be a non-empty random token generated at read time"
  }

  assert {
    condition     = data.tencentcloud_teo_multi_path_gateways_1215.by_keyword.id != ""
    error_message = "the keyword-filtered query should also produce a non-empty random token"
  }

  assert {
    condition     = data.tencentcloud_teo_multi_path_gateways_1215.by_type.id != ""
    error_message = "the type-filtered query should also produce a non-empty random token"
  }

  # The configured query input must be echoed back from the config.
  assert {
    condition     = data.tencentcloud_teo_multi_path_gateways_1215.all_gateways.zone_id == var.zone_id
    error_message = "zone_id should be the queried site ID, got: ${data.tencentcloud_teo_multi_path_gateways_1215.all_gateways.zone_id}"
  }

  # The configured filters must be kept in state exactly as written.
  assert {
    condition = (
      length(data.tencentcloud_teo_multi_path_gateways_1215.by_type.filters) == 1 &&
      data.tencentcloud_teo_multi_path_gateways_1215.by_type.filters[0].name == "gateway-type" &&
      data.tencentcloud_teo_multi_path_gateways_1215.by_type.filters[0].values == tolist(["cloud"])
    )
    error_message = "filters should keep the configured gateway-type filter, got: ${jsonencode(data.tencentcloud_teo_multi_path_gateways_1215.by_type.filters)}"
  }

  assert {
    condition = (
      length(data.tencentcloud_teo_multi_path_gateways_1215.by_keyword.filters) == 1 &&
      data.tencentcloud_teo_multi_path_gateways_1215.by_keyword.filters[0].name == "keyword" &&
      data.tencentcloud_teo_multi_path_gateways_1215.by_keyword.filters[0].values == tolist([local.name])
    )
    error_message = "filters should keep the configured keyword filter, got: ${jsonencode(data.tencentcloud_teo_multi_path_gateways_1215.by_keyword.filters)}"
  }

  # The gateway created by this case must exist with a non-empty cloud ID and
  # its configured name.
  assert {
    condition     = local.created_gateway.gateway_id != ""
    error_message = "the gateway created by the case should have a non-empty gateway_id"
  }

  assert {
    condition     = local.created_gateway.gateway_name == local.name && local.name != ""
    error_message = "the created gateway should carry the configured name ${local.name}, got: ${local.created_gateway.gateway_name}"
  }

  # gateways is a Computed list returned by the real DescribeMultiPathGateways.
  assert {
    condition     = can(length(local.all_gateways)) && length(local.all_gateways) >= 1
    error_message = "the unfiltered query of site ${var.zone_id} should return at least the gateway created by the case, got ${try(length(local.all_gateways), -1)}"
  }

  # Every returned gateway must carry a non-empty gateway_id / gateway_name, a
  # documented gateway_type and status, and a readable port / region / lines /
  # need_confirm shape.
  assert {
    condition = alltrue([
      for g in local.all_gateways :
      g.gateway_id != "" &&
      g.gateway_name != "" &&
      contains(["cloud", "private"], g.gateway_type) &&
      contains(["creating", "online", "offline", "disable"], g.status) &&
      g.gateway_port >= 1 && g.gateway_port <= 65535 &&
      can(g.gateway_ip) && can(g.region_id) && can(g.need_confirm) &&
      can(length(g.lines)) &&
      alltrue([for l in g.lines : can(l.line_id) && can(l.line_type) && can(l.line_address) && can(l.proxy_id) && can(l.rule_id)])
    ])
    error_message = "every returned gateway should expose a valid gateway_id / gateway_name / gateway_type / gateway_port / status and readable gateway_ip / region_id / need_confirm / lines, got: ${jsonencode(local.all_gateways)}"
  }

  # The created gateway must be part of the unfiltered result, with its
  # configured fields read back from the cloud.
  assert {
    condition = (
      length(local.found_in_all) == 1 &&
      local.found_in_all[0].gateway_id == local.created_gateway.gateway_id &&
      local.found_in_all[0].gateway_name == local.name &&
      local.found_in_all[0].gateway_type == local.gateway_type &&
      local.found_in_all[0].region_id == local.region_id &&
      local.found_in_all[0].status != "" &&
      local.found_in_all[0].need_confirm != null
    )
    error_message = "the created gateway should appear in the unfiltered result with name=${local.name}, type=${local.gateway_type}, region_id=${local.region_id}, got: ${jsonencode(local.found_in_all)}"
  }

  # The gateway-type filter is pushed down to the cloud: only cloud gateways
  # may come back, and the created cloud gateway must be one of them.
  assert {
    condition = alltrue([
      for g in local.type_gateways :
      g.gateway_type == "cloud"
    ])
    error_message = "the gateway-type filter should only return cloud gateways, got: ${jsonencode([for g in local.type_gateways : g.gateway_type])}"
  }

  assert {
    condition = (
      length(local.found_in_type) == 1 &&
      local.found_in_type[0].gateway_id == local.created_gateway.gateway_id
    )
    error_message = "the gateway-type=cloud filter should return the created cloud gateway, got: ${jsonencode([for g in local.type_gateways : { gateway_id = g.gateway_id, gateway_type = g.gateway_type }])}"
  }

  # The keyword filter must return the created gateway as well.
  assert {
    condition = (
      length(local.found_in_keyword) == 1 &&
      local.found_in_keyword[0].gateway_id == local.created_gateway.gateway_id &&
      local.found_in_keyword[0].gateway_name == local.name
    )
    error_message = "the keyword filter should return the created gateway with name ${local.name}, got: ${jsonencode([for g in local.keyword_gateways : { gateway_id = g.gateway_id, gateway_name = g.gateway_name }])}"
  }

  # Filtering can never return more gateways than the unfiltered query.
  assert {
    condition     = length(local.keyword_gateways) <= length(local.all_gateways) && length(local.type_gateways) <= length(local.all_gateways)
    error_message = "a filtered query should not return more gateways than the unfiltered query of the same site"
  }
}

# Second run: `gateway_name` is Optional and not ForceNew, so overriding the
# name prefix updates the gateway in place; the data sources must then observe
# the new name returned by the cloud.
run "update_then_read_new_name" {
  command = apply

  variables {
    gateway_name_prefix = "tfagv2"
  }

  assert {
    condition     = data.tencentcloud_teo_multi_path_gateways_1215.all_gateways.id != ""
    error_message = "the read after update should produce a non-empty random token"
  }

  assert {
    condition     = local.created_gateway.gateway_name == local.name && local.name != ""
    error_message = "the updated gateway should carry the new name ${local.name}, got: ${local.created_gateway.gateway_name}"
  }

  assert {
    condition = (
      length(local.found_in_all) == 1 &&
      local.found_in_all[0].gateway_id == local.created_gateway.gateway_id &&
      local.found_in_all[0].gateway_name == local.created_gateway.gateway_name &&
      local.found_in_all[0].gateway_name == local.name
    )
    error_message = "the unfiltered read after update should report the new name for the gateway created by the case, got: ${jsonencode(local.found_in_all)}"
  }

  assert {
    condition = (
      length(local.found_in_keyword) == 1 &&
      local.found_in_keyword[0].gateway_id == local.created_gateway.gateway_id &&
      local.found_in_keyword[0].gateway_name == local.created_gateway.gateway_name
    )
    error_message = "the keyword-filtered read should return the updated gateway with the new name, got: ${jsonencode([for g in local.keyword_gateways : { gateway_id = g.gateway_id, gateway_name = g.gateway_name }])}"
  }

  assert {
    condition = (
      length(local.found_in_type) == 1 &&
      local.found_in_type[0].gateway_id == local.created_gateway.gateway_id &&
      local.found_in_type[0].gateway_name == local.created_gateway.gateway_name
    )
    error_message = "the gateway-type-filtered read should still return the updated gateway with the new name, got: ${jsonencode(local.found_in_type)}"
  }
}

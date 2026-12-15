provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# Configuration shapes of data.tencentcloud_teo_multi_path_gateways_1215
# (DescribeMultiPathGateways, TEO v2022-09-01).
#
# Query inputs:
#   zone_id  string                         Required
#   filters  list(object)                   Optional
#     name   string                         Required
#     values list(string)                   Required
# Computed:
#   id       string                         (random token)
#   gateways list(object)                   { gateway_id, gateway_name,
#                                             gateway_type, gateway_port,
#                                             status, gateway_ip, region_id,
#                                             lines[{line_id, line_type,
#                                                    line_address, proxy_id,
#                                                    rule_id}],
#                                             need_confirm }
# ---------------------------------------------------------------------------

# Minimal configuration: optional filters omitted.
data "tencentcloud_teo_multi_path_gateways_1215" "minimal" {
  zone_id = "zone-mock1215-min"
}

# Full configuration with filters.
data "tencentcloud_teo_multi_path_gateways_1215" "full" {
  zone_id = "zone-mock1215"

  filters = [
    {
      name   = "gateway-type"
      values = ["cloud"]
    },
  ]
}

# Inputs wired through variables.
data "tencentcloud_teo_multi_path_gateways_1215" "from_vars" {
  zone_id = var.zone_id
  filters = var.filters
}

output "minimal_gateway_count" {
  value = length(data.tencentcloud_teo_multi_path_gateways_1215.minimal.gateways)
}

output "full_first_gateway_id" {
  value = one([
    for g in data.tencentcloud_teo_multi_path_gateways_1215.full.gateways : g.gateway_id
  ])
}

output "full_gateway_projections" {
  value = flatten([
    for g in data.tencentcloud_teo_multi_path_gateways_1215.full.gateways : [
      {
        gateway_id   = g.gateway_id
        gateway_name = g.gateway_name
        gateway_type = g.gateway_type
        gateway_port = g.gateway_port
        status       = g.status
        gateway_ip   = g.gateway_ip
        region_id    = g.region_id
        need_confirm = g.need_confirm
        line_ids     = [for l in g.lines : l.line_id]
        line_types   = [for l in g.lines : l.line_type]
      }
    ]
  ])
}

output "from_vars_zone_id" {
  value = data.tencentcloud_teo_multi_path_gateways_1215.from_vars.zone_id
}

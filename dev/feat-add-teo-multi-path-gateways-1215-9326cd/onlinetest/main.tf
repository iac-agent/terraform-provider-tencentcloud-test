provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for tencentcloud_teo_multi_path_gateways_1215
# (teo v2022-09-01, framework stack, data source only: the single Read calls
# DescribeMultiPathGateways with ZoneId / Filters (Offset / Limit paging is
# handled internally by the provider) and maps the returned Gateways list
# (gateway_id / gateway_name / gateway_type / gateway_port / status / gateway_ip
# / region_id / lines[line_id, line_type, line_address, proxy_id, rule_id] /
# need_confirm) into state; `id` is a random token generated at read time).
#
# The data source is read-only, so this case creates its own multi-path gateway
# (tencentcloud_teo_multi_path_gateway) inside the given EdgeOne site and then
# queries it back through the data source, so every assertion is checked
# against a known cloud object returned by the real DescribeMultiPathGateways
# API. The gateway is destroyed by `terraform test` at teardown (no deletion
# protection is involved), so the case leaves nothing behind. The site
# (zone_id) is only a container supplied at execution time and is never
# modified or deleted.
# ==============================================================================

locals {
  # Unique suffix keeps the gateway name from colliding with objects left in
  # the account by other runs; the cloud limits a gateway name to 16 chars.
  suffix = formatdate("MMDDhhmmss", timestamp())
  name   = "${var.gateway_name_prefix}${local.suffix}"

  # Fixed fixture: cloud gateway in the provider region.
  gateway_type = "cloud"
  region_id    = var.region
}

resource "tencentcloud_teo_multi_path_gateway" "example-tfagentflow" {
  zone_id      = var.zone_id
  gateway_type = local.gateway_type
  gateway_name = local.name
  region_id    = local.region_id
}

# Unfiltered query: only the Required zone_id is set, i.e. "return every
# multi-path gateway of this site". depends_on makes the read happen after the
# gateway above exists, so the freshly created gateway is part of the result.
data "tencentcloud_teo_multi_path_gateways_1215" "all_gateways" {
  zone_id = var.zone_id

  depends_on = [tencentcloud_teo_multi_path_gateway.example-tfagentflow]
}

# Filtered query by keyword (gateway name keyword): must return the gateway
# created by this case.
data "tencentcloud_teo_multi_path_gateways_1215" "by_keyword" {
  zone_id = var.zone_id

  filters = [
    {
      name   = "keyword"
      values = [local.name]
    },
  ]

  depends_on = [tencentcloud_teo_multi_path_gateway.example-tfagentflow]
}

# Filtered query by gateway-type: only cloud gateways may be returned.
data "tencentcloud_teo_multi_path_gateways_1215" "by_type" {
  zone_id = var.zone_id

  filters = [
    {
      name   = "gateway-type"
      values = ["cloud"]
    },
  ]

  depends_on = [tencentcloud_teo_multi_path_gateway.example-tfagentflow]
}

locals {
  all_gateways      = data.tencentcloud_teo_multi_path_gateways_1215.all_gateways.gateways
  keyword_gateways  = data.tencentcloud_teo_multi_path_gateways_1215.by_keyword.gateways
  type_gateways     = data.tencentcloud_teo_multi_path_gateways_1215.by_type.gateways
  created_gateway   = tencentcloud_teo_multi_path_gateway.example-tfagentflow
  found_in_keyword  = [for g in local.keyword_gateways : g if g.gateway_id == tencentcloud_teo_multi_path_gateway.example-tfagentflow.gateway_id]
  found_in_all      = [for g in local.all_gateways : g if g.gateway_id == tencentcloud_teo_multi_path_gateway.example-tfagentflow.gateway_id]
  found_in_type     = [for g in local.type_gateways : g if g.gateway_id == tencentcloud_teo_multi_path_gateway.example-tfagentflow.gateway_id]
}

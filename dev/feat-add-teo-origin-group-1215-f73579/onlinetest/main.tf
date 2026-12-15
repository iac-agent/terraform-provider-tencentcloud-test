provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for tencentcloud_teo_origin_group_1215 (teo v2022-09-01, framework
# stack, data source only: the single Read calls DescribeOriginGroup with
# ZoneId / Filters (Offset / Limit paging handled internally by the provider)
# and maps the returned OriginGroups list (group_id / name / type / records /
# references / create_time / update_time / host_header) into state; `id` is a
# random token generated at read time).
#
# Because the data source is read-only, the case creates its own origin group
# (tencentcloud_teo_origin_group) inside the given EdgeOne site and then queries
# it back through the data source, so every assertion is checked against a
# known cloud object returned by the real DescribeOriginGroup API. The origin
# group is destroyed by `terraform test` at teardown (no deletion protection is
# involved), so the case leaves nothing behind. The site (zone_id) is only a
# container supplied at execution time - it is never modified or deleted.
# ==============================================================================

locals {
  # Unique suffix keeps the origin group name from colliding with objects left
  # in the account by other runs or by real users.
  suffix = formatdate("MMDDhhmmss", timestamp())
  name   = "${var.origin_group_name_prefix}-${local.suffix}"

  # Fixed record fixture created with the origin group and asserted back from
  # the data source (documentation IPv4 range, no real host is contacted).
  record_value  = "192.0.2.1"
  record_weight = 50
  group_type    = "GENERAL"
}

resource "tencentcloud_teo_origin_group" "example-tfagentflow" {
  zone_id = var.zone_id
  name    = local.name
  type    = local.group_type

  records {
    record = local.record_value
    type   = "IP_DOMAIN"
    weight = local.record_weight
  }
}

# Unfiltered query: only zone_id is set, i.e. "return every origin group of
# this site". depends_on makes the read happen after the origin group above
# exists, so the freshly created group is part of the result.
data "tencentcloud_teo_origin_group_1215" "all_groups" {
  zone_id = var.zone_id

  depends_on = [tencentcloud_teo_origin_group.example-tfagentflow]
}

# Filtered query by origin-group-name (exact match): must return exactly the
# origin group created by this case.
data "tencentcloud_teo_origin_group_1215" "by_name" {
  zone_id = var.zone_id

  filters = [
    {
      name   = "origin-group-name"
      values = [local.name]
      fuzzy  = false
    }
  ]

  depends_on = [tencentcloud_teo_origin_group.example-tfagentflow]
}

# Filtered query by origin-group-id: must return the same single group.
data "tencentcloud_teo_origin_group_1215" "by_id" {
  zone_id = var.zone_id

  filters = [
    {
      name   = "origin-group-id"
      values = [tencentcloud_teo_origin_group.example-tfagentflow.origin_group_id]
      fuzzy  = false
    }
  ]

  depends_on = [tencentcloud_teo_origin_group.example-tfagentflow]
}

locals {
  all_groups  = data.tencentcloud_teo_origin_group_1215.all_groups.origin_groups
  name_groups = data.tencentcloud_teo_origin_group_1215.by_name.origin_groups
  id_groups   = data.tencentcloud_teo_origin_group_1215.by_id.origin_groups
}

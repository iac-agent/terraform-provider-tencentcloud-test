provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for tencentcloud_teo_custom_groups_1207 (teo v20220901, framework
# stack, data source only). The single Read calls DescribeCustomGroups with
# ZoneId / GroupTypes (the provider pages internally with Offset / Limit) and
# maps CustomGroups[].{GroupId, GroupName, GroupType, GroupItems[],
# GroupItemTotalCount, RefCount} into state; `id` is a random token generated
# at read time.
#
# The data source is read-only, so nothing is created remotely: it only queries
# the custom groups of an existing EdgeOne site (zone_id) owned by the execution
# credentials. The site itself is never modified or deleted, deletion
# protection is not involved and the case can be destroyed completely (there is
# nothing to destroy).
# ==============================================================================

locals {
  # group_types is a comma separated string so the filter can be driven from a
  # single execution-time parameter; the data source wants a list of strings.
  requested_group_types = [for t in split(",", var.group_types) : trimspace(t) if trimspace(t) != ""]
}

# Filtered query: the case under test, GroupTypes driven by the caller.
data "tencentcloud_teo_custom_groups_1207" "filtered" {
  zone_id     = var.zone_id
  group_types = local.requested_group_types
}

# Unfiltered query: same site without GroupTypes ("query all types"), used to
# prove on real data that the type filter really narrows the result set.
data "tencentcloud_teo_custom_groups_1207" "all_types" {
  zone_id = var.zone_id
}

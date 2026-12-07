provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for tencentcloud_teo_ip_group_references_1207 (teo v20220901,
# framework stack, data source only: the single Read calls
# DescribeIPGroupReferences with ZoneId / GroupId and maps the returned
# References list (zone_id / entity_type / entity_id / entity_name /
# sub_entity_type / sub_entity_id / sub_entity_name) into state; `id` is a
# random token generated at read time).
#
# The data source is read-only, so the case creates nothing remotely: it only
# queries an existing EdgeOne site (zone_id) and an existing IP group
# (group_id) that must belong to the execution credentials. Both inputs are
# variables supplied at execution time - no parameter value is committed here -
# they are never modified, and terraform test teardown has nothing to destroy,
# so the case can never leave residue behind.
# ==============================================================================

data "tencentcloud_teo_ip_group_references_1207" "example" {
  zone_id  = var.zone_id
  group_id = var.group_id
}

# Second identical query used by the test to prove Read is deterministic for the
# same (zone_id, group_id): both reads must return the same number of
# references. Only the random `id` token differs between them.
data "tencentcloud_teo_ip_group_references_1207" "repeat" {
  zone_id  = var.zone_id
  group_id = var.group_id
}

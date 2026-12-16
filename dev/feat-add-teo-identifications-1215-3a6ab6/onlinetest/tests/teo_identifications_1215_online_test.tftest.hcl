# Online tests for tencentcloud_teo_identifications_1215
# (DescribeIdentifications, TEO v2022-09-01).
#
# The data source is read-only and takes no override/mock: every assertion
# below is checked against the value returned by the real cloud API at apply
# time. The provider Read calls DescribeIdentifications with the Required
# filters list(object{name, values}) - name = "zone-name", values =
# [var.zone_name] - pages Offset / Limit internally and maps the returned
# Identifications list into state; `id` is a random token generated at read
# time.
#
# Authoritative shape (provider schema / IACP responseParams):
#   filters list(object{name string Required, values list(string) Required}) Required
#   id      string Computed (random token)
#   identifications list(object{
#             zone_name, domain, status,
#             ascription{ subdomain, record_type, record_value },
#             original_name_servers list(string),
#             file_ascription{ identify_path, identify_content } }) Computed
#
# Covered here:
#   - Read: random `id` token non-empty, the Required filter input echoed back
#     from config, identifications list readable, every returned item carries a
#     non-empty zone_name, a documented status enum (pending / finished) and
#     readable nested ascription / file_ascription / original_name_servers;
#   - Read with the zone-name filter: every returned item belongs to the
#     queried site (zone_name == var.zone_name);
#   - Read repeatability: a second apply re-runs Read against the real cloud
#     and must return the same identification entries.
# The data source is read-only: no Create/Update/Delete is exercised, nothing
# is created remotely, terraform test teardown is a no-op and no existing
# cloud resource is referenced by ID, so the case leaves no residue.

run "query_identifications_online" {
  command = apply

  # (1) state id non-empty: random token built at read time.
  assert {
    condition     = length(data.tencentcloud_teo_identifications_1215.filtered.id) > 0
    error_message = "the data source should produce a non-empty random id token"
  }

  # The Required query input must be echoed back from the config.
  assert {
    condition = (
      length(data.tencentcloud_teo_identifications_1215.filtered.filters) == 1 &&
      data.tencentcloud_teo_identifications_1215.filtered.filters[0].name == "zone-name" &&
      tolist(data.tencentcloud_teo_identifications_1215.filtered.filters[0].values) == tolist([var.zone_name])
    )
    error_message = "the configured zone-name filter should be preserved in state, got: ${jsonencode(data.tencentcloud_teo_identifications_1215.filtered.filters)}"
  }

  # identifications is Computed and must always be a readable (possibly empty)
  # list - a site that has never been verified yields an empty list.
  assert {
    condition     = data.tencentcloud_teo_identifications_1215.filtered.identifications != null
    error_message = "identifications should be a non-null list after Read"
  }

  assert {
    condition     = can(length(local.identifications)) && output.identifications_count == length(local.identifications)
    error_message = "the query should return a readable identifications list whose length matches the output projection"
  }

  # (2) real-cloud readback: every returned identification must carry a
  # non-empty zone_name, a documented status enum, and readable nested fields
  # (domain is empty for a site-level identification, non-empty for a
  # subdomain one - so it is only checked for readability).
  assert {
    condition = alltrue([
      for i in local.identifications :
      i.zone_name != "" &&
      contains(["pending", "finished"], i.status) &&
      can(i.domain) &&
      can(length(i.original_name_servers)) &&
      can(i.ascription.subdomain) && can(i.ascription.record_type) && can(i.ascription.record_value) &&
      can(i.file_ascription.identify_path) && can(i.file_ascription.identify_content)
    ])
    error_message = "every identification should expose a non-empty zone_name, a documented status (pending / finished) and readable nested fields, got: ${jsonencode(local.identifications)}"
  }

  # The zone-name filter is pushed down to the cloud: every returned entry must
  # belong to the queried site.
  assert {
    condition = alltrue([
      for i in local.identifications : i.zone_name == var.zone_name
    ])
    error_message = "the zone-name filter should return only entries of site ${var.zone_name}, got: ${jsonencode(output.identification_zone_names)}"
  }

  # The DNS verification block, when present, must carry non-empty record
  # type / value / subdomain (cloud fills the whole block or leaves it null).
  assert {
    condition = alltrue([
      for i in local.identifications :
      i.ascription == null ? true : (
        i.ascription.subdomain != "" &&
        i.ascription.record_type != "" &&
        i.ascription.record_value != ""
      )
    ])
    error_message = "a present ascription block should carry a non-empty subdomain / record_type / record_value, got: ${jsonencode([for i in local.identifications : i.ascription])}"
  }

  # The file verification block, when present, must carry a non-empty path and
  # content (cloud fills the whole block or leaves it null).
  assert {
    condition = alltrue([
      for i in local.identifications :
      i.file_ascription == null ? true : (
        i.file_ascription.identify_path != "" &&
        i.file_ascription.identify_content != ""
      )
    ])
    error_message = "a present file_ascription block should carry a non-empty identify_path / identify_content, got: ${jsonencode([for i in local.identifications : i.file_ascription])}"
  }
}

run "requery_is_stable" {
  command = apply

  # Second apply re-runs Read against the real cloud (the data source has no
  # Optional mutable argument, so there is no update path - this run covers the
  # refresh / read-stability behaviour instead).
  assert {
    condition     = length(data.tencentcloud_teo_identifications_1215.filtered.id) > 0
    error_message = "a repeated Read should still produce a non-empty random id token"
  }

  assert {
    condition = (
      length(data.tencentcloud_teo_identifications_1215.filtered.filters) == 1 &&
      data.tencentcloud_teo_identifications_1215.filtered.filters[0].name == "zone-name" &&
      tolist(data.tencentcloud_teo_identifications_1215.filtered.filters[0].values) == tolist([var.zone_name])
    )
    error_message = "the configured zone-name filter should still be preserved in state after a repeated Read"
  }

  # The identification entries returned for the site must be stable across the
  # two reads (comparing the projected (zone_name, domain, status) triples
  # recorded by the first run).
  assert {
    condition = jsonencode(output.identification_signatures) == jsonencode(run.query_identifications_online.identification_signatures)
    error_message = "a repeated Read should return the same identification entries, first: ${jsonencode(run.query_identifications_online.identification_signatures)}, now: ${jsonencode(output.identification_signatures)}"
  }

  assert {
    condition = alltrue([
      for i in local.identifications :
      i.zone_name != "" &&
      contains(["pending", "finished"], i.status)
    ])
    error_message = "every identification should still expose a non-empty zone_name and a documented status after a repeated Read, got: ${jsonencode(local.identifications)}"
  }

  assert {
    condition = alltrue([
      for i in local.identifications : i.zone_name == var.zone_name
    ])
    error_message = "the repeated Read should still honour the zone-name filter for site ${var.zone_name}"
  }
}

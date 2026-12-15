# Online tests for tencentcloud_teo_zones_1215 (DescribeZones, TEO v2022-09-01).
#
# The data source is read-only and takes no override/mock: every assertion
# below is checked against the value returned by the real cloud API at apply
# time. The provider Read pages DescribeZones internally with Offset / Limit
# and maps the returned Zones list into state; `id` is a random token generated
# at read time.
#
# Authoritative shape (provider schema):
#   filters list(object{name string Required, values list(string) Required,
#                       fuzzy bool Optional}) Optional
#   id      string Computed (random token)
#   zones   list(object{
#             zone_id, zone_name, original_name_servers, name_servers, status,
#             type, paused, cname_speed_up, cname_status,
#             tags[{tag_key, tag_value}],
#             resources[{id, pay_mode, create_time, enable_time, expire_time,
#                        status, sv[{key, value}], auto_renew_flag, plan_id,
#                        area}],
#             created_on, modified_on, area}) Computed
#
# Covered here:
#   - Read (unfiltered): random `id` token non-empty, zones list readable,
#     every returned site carries a non-empty zone_id / zone_name and
#     documented enum values, nested tags/resources readable, ids unique;
#   - Read (filters): exact site-name filter returns exactly the queried site
#     (zone_name == the filtered site name), the fuzzy site-name filter returns a
#     superset containing that site, and the configured filters are kept in
#     state;
#   - Read repeatability: a second apply re-runs Read against the real cloud
#     and must return the same zone_id set (the state id token is regenerated
#     on every Read).
# The data source is read-only: no Create/Update/Delete is exercised, nothing
# is created remotely, terraform test teardown is a no-op and no existing
# cloud resource is referenced by ID, so the case leaves no residue.

run "read_zones_online" {
  command = apply

  # (1) state id non-empty on all three reads: random token built at read time.
  assert {
    condition     = length(data.tencentcloud_teo_zones_1215.all.id) > 0
    error_message = "the unfiltered query should produce a non-empty random id token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_zones_1215.by_name.id) > 0
    error_message = "the name-filtered query should produce a non-empty random id token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_zones_1215.by_name_fuzzy.id) > 0
    error_message = "the fuzzy name-filtered query should produce a non-empty random id token"
  }

  # zones is Computed and must always be a readable (possibly empty) list.
  assert {
    condition     = data.tencentcloud_teo_zones_1215.all.zones != null
    error_message = "zones should be a non-null list after Read"
  }

  assert {
    condition     = can(length(local.all_zones)) && output.all_zone_count == length(local.all_zones)
    error_message = "the unfiltered query should return a readable zones list whose length matches the output projection"
  }

  # The account that owns the execution credentials must own at least one
  # EdgeOne site for the filtered assertions below to be meaningful.
  assert {
    condition     = length(local.all_zones) > 0
    error_message = "DescribeZones should return at least one site for the execution credentials, got an empty list"
  }

  # The configured query input must be echoed back from the config on the
  # filtered data sources (filters name/values/fuzzy kept in state).
  assert {
    condition = (
      length(data.tencentcloud_teo_zones_1215.by_name.filters) == 1 &&
      data.tencentcloud_teo_zones_1215.by_name.filters[0].name == "name" &&
      data.tencentcloud_teo_zones_1215.by_name.filters[0].values == tolist([local.filter_name]) &&
      data.tencentcloud_teo_zones_1215.by_name.filters[0].fuzzy == false
    )
    error_message = "the exact filter (name = name, values = [${local.filter_name}], fuzzy = false) should be preserved in state"
  }

  assert {
    condition = (
      length(data.tencentcloud_teo_zones_1215.by_name_fuzzy.filters) == 1 &&
      data.tencentcloud_teo_zones_1215.by_name_fuzzy.filters[0].fuzzy == true
    )
    error_message = "the fuzzy filter (fuzzy = true) should be preserved in state"
  }

  # (2) real-cloud readback of the unfiltered result: every site must carry a
  # non-empty zone_id / zone_name and documented enum values.
  assert {
    condition = alltrue([
      for z in local.all_zones :
      z.zone_id != "" && z.zone_name != "" &&
      contains(local.statuses, z.status) &&
      z.type != "" && z.area != ""
    ])
    error_message = "every site should expose a non-empty zone_id / zone_name and documented status / type / area, got: ${jsonencode([for z in local.all_zones : { zone_id = z.zone_id, zone_name = z.zone_name, status = z.status, type = z.type, area = z.area }])}"
  }

  # zone_id is the stable identity of a site: it must be unique in the result.
  assert {
    condition     = length(distinct(local.all_zone_ids)) == length(local.all_zone_ids)
    error_message = "zone_id values should be unique, got: ${jsonencode(local.all_zone_ids)}"
  }

  # Every site id follows the documented "zone-<alphanumeric>" cloud naming.
  assert {
    condition = alltrue([
      for id in local.all_zone_ids : can(regex("^zone-\\S+$", id))
    ])
    error_message = "every zone_id should look like zone-xxxxxxxxxxxx, got: ${jsonencode(local.all_zone_ids)}"
  }

  # The computed nested attributes (NS lists, tags, resources with sv, paused
  # flag, cname fields and timestamps) must be readable on every site.
  assert {
    condition = alltrue([
      for z in local.all_zones :
      can(z.original_name_servers) && can(length(z.name_servers)) &&
      can(z.paused) && can(z.cname_speed_up) && can(z.cname_status) &&
      can(z.created_on) && can(z.modified_on) &&
      can(length(z.tags)) &&
      alltrue([for t in z.tags : can(t.tag_key) && can(t.tag_value)]) &&
      can(length(z.resources)) &&
      alltrue([
        for r in z.resources :
        can(r.id) && can(r.pay_mode) && can(r.create_time) && can(r.enable_time) &&
        can(r.expire_time) && can(r.status) && can(r.auto_renew_flag) &&
        can(r.plan_id) && can(r.area) &&
        can(length(r.sv)) &&
        alltrue([for sv in r.sv : can(sv.key) && can(sv.value)])
      ])
    ])
    error_message = "every site should expose readable nested tags / resources / sv and the remaining computed fields, got: ${jsonencode(local.all_zones)}"
  }

  # The exact site-name filter must return exactly the queried site.
  assert {
    condition     = length(local.name_zones) == 1
    error_message = "the exact name filter for site ${local.filter_name} should return exactly one site, got ${length(local.name_zones)}: ${jsonencode(local.name_zone_ids)}"
  }

  assert {
    condition = alltrue([
      for z in local.name_zones : z.zone_name == local.filter_name
    ])
    error_message = "the exact name filter should return only the site named ${local.filter_name}, got: ${jsonencode(output.by_name_zone_names)}"
  }

  # The filtered site must be one of the sites in the unfiltered result, and its
  # zone_id must be identical in both reads (real cloud consistency).
  assert {
    condition = alltrue([
      for id in local.name_zone_ids : contains(local.all_zone_ids, id)
    ])
    error_message = "the exact filtered site id ${jsonencode(local.name_zone_ids)} should also appear in the unfiltered result ${jsonencode(local.all_zone_ids)}"
  }

  # The fuzzy site-name filter is a superset of the exact match: it must
  # contain every site returned by the exact filter.
  assert {
    condition = alltrue([
      for id in local.name_zone_ids : contains(local.fuzzy_zone_ids, id)
    ])
    error_message = "the fuzzy name filter result ${jsonencode(local.fuzzy_zone_ids)} should contain the exact match ${jsonencode(local.name_zone_ids)}"
  }
}

run "requery_is_stable" {
  command = apply

  # Second apply re-runs Read against the real cloud (the data source has no
  # Optional mutable argument, so there is no update path - this run covers the
  # refresh / read-stability behaviour instead).
  assert {
    condition     = length(data.tencentcloud_teo_zones_1215.all.id) > 0
    error_message = "a repeated Read should still produce a non-empty random id token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_zones_1215.by_name.id) > 0
    error_message = "a repeated filtered Read should still produce a non-empty random id token"
  }

  # The site id set returned by the unfiltered query must be stable across the
  # two reads.
  assert {
    condition     = jsonencode(local.all_zone_ids) == jsonencode(run.read_zones_online.all_zone_ids)
    error_message = "a repeated Read should return the same zone_id set, first: ${jsonencode(run.read_zones_online.all_zone_ids)}, now: ${jsonencode(local.all_zone_ids)}"
  }

  # The exact name filter must keep returning exactly the queried site.
  assert {
    condition = (
      length(local.name_zones) == 1 &&
      local.name_zones[0].zone_name == local.filter_name
    )
    error_message = "a repeated exact name filter should still return exactly the site ${local.filter_name}, got: ${jsonencode(output.by_name_zone_names)}"
  }

  assert {
    condition = alltrue([
      for z in local.all_zones :
      z.zone_id != "" && z.zone_name != "" &&
      contains(local.statuses, z.status) &&
      z.type != "" && z.area != ""
    ])
    error_message = "every site should still expose a non-empty zone_id / zone_name and documented enums after a repeated Read, got: ${jsonencode([for z in local.all_zones : { zone_id = z.zone_id, zone_name = z.zone_name, status = z.status, type = z.type, area = z.area }])}"
  }
}

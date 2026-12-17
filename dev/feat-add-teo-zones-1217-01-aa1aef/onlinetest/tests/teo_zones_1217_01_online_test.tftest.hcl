# Online tests for tencentcloud_teo_zones_1217_01 (DescribeZones, TEO v2022-09-01).
#
# No override/mock is used: every assertion below is evaluated against the
# values returned by the real cloud API at apply time. The provider Read pages
# DescribeZones internally with Offset / Limit and forwards the optional
# Filters list(object{name, values, fuzzy}), Order and Direction, then maps the
# returned Zones list into state. `id` is a random token built at read time
# (JSON resource_id = fwHelper.BuildToken()).
#
# Authoritative schema (provider):
#   filters   list(object{name string Required, values list(string) Required,
#                         fuzzy bool Optional}) Optional
#   order     string Optional
#   direction string Optional
#   id        string Computed (random token)
#   zones     list(object{
#               zone_id, zone_name, alias_zone_name, area, type, status,
#               cname_status, active_status, lock_status, paused, is_fake,
#               cname_speed_up, created_on, modified_on,
#               tags[{tag_key, tag_value}],
#               resources[{id, pay_mode, create_time, enable_time,
#                          expire_time, status, auto_renew_flag, plan_id,
#                          area, group, zone_number, type, sv[{key, value}]}],
#               ns_detail{...}, cname_detail{...}, dnspod_detail{...},
#               work_mode_infos[{config_group_type, work_mode}],
#               original_name_servers, name_servers, ...}) Computed
#
# Covered here:
#   - Read (unfiltered): random `id` token non-empty, zones list readable,
#     every returned site carries a non-empty zone_id / zone_name and documented
#     enum values, zone_id values unique and matching the `zone-` prefix, nested
#     tags / resources / sv / work_mode_infos readable;
#   - Read (filters): exact zone-name filter (fuzzy = false) returns exactly the
#     queried site, fuzzy zone-name filter (fuzzy = true) returns a superset
#     containing the exact match, the configured filters are preserved in state;
#   - Read (order/direction): order = zone-name with direction asc / desc
#     returns the same site set in reverse order and the order / direction
#     inputs are preserved in state;
#   - Read repeatability: a second apply re-reads the real cloud and returns the
#     same zone_id set (the state id token is regenerated on every Read).
# The data source is read-only: no Create/Update/Delete is exercised, nothing
# is created remotely, terraform test teardown is a no-op and no pre-existing
# cloud object is referenced by a hard-coded ID, so the case leaves no residue.

run "read_unfiltered_zones" {
  command = apply

  # (1) state id non-empty: random token built at read time.
  assert {
    condition     = length(data.tencentcloud_teo_zones_1217_01.all.id) > 0
    error_message = "the unfiltered query should produce a non-empty random id token"
  }

  # zones is Computed and must always be a readable (possibly empty) list.
  assert {
    condition     = data.tencentcloud_teo_zones_1217_01.all.zones != null
    error_message = "zones should be a non-null list after Read"
  }

  assert {
    condition     = can(length(local.all_zones)) && output.all_zone_count == length(local.all_zones)
    error_message = "the unfiltered query should return a readable zones list whose length matches the output projection"
  }

  # The execution credentials must own at least one EdgeOne site for the
  # filtered assertions below to be meaningful.
  assert {
    condition     = length(local.all_zones) > 0
    error_message = "DescribeZones should return at least one site for the execution credentials, got an empty list"
  }

  # Omitted Optional inputs must stay null in state.
  assert {
    condition = (
      data.tencentcloud_teo_zones_1217_01.all.filters == null &&
      data.tencentcloud_teo_zones_1217_01.all.order == null &&
      data.tencentcloud_teo_zones_1217_01.all.direction == null
    )
    error_message = "omitted Optional filters / order / direction should stay null in state"
  }

  # Real-cloud readback: every site must carry a non-empty zone_id / zone_name
  # and documented enum values.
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

  # The computed nested attributes (tags, resources with sv, work_mode_infos and
  # the remaining scalar fields) must be readable on every site.
  assert {
    condition = alltrue([
      for z in local.all_zones :
      can(z.alias_zone_name) && can(z.cname_status) && can(z.active_status) &&
      can(z.lock_status) && can(z.paused) && can(z.is_fake) &&
      can(z.cname_speed_up) && can(z.created_on) && can(z.modified_on) &&
      can(length(z.original_name_servers)) && can(length(z.name_servers)) &&
      can(length(z.tags)) &&
      alltrue([for t in z.tags : can(t.tag_key) && can(t.tag_value)]) &&
      can(length(z.resources)) &&
      alltrue([
        for r in z.resources :
        can(r.id) && can(r.pay_mode) && can(r.create_time) && can(r.enable_time) &&
        can(r.expire_time) && can(r.status) && can(r.auto_renew_flag) &&
        can(r.plan_id) && can(r.area) && can(r.group) && can(r.zone_number) &&
        can(r.type) &&
        can(length(r.sv)) &&
        alltrue([for sv in r.sv : can(sv.key) && can(sv.value) && can(sv.pack)])
      ]) &&
      can(length(z.work_mode_infos)) &&
      alltrue([for w in z.work_mode_infos : can(w.config_group_type) && can(w.work_mode)])
    ])
    error_message = "every site should expose readable nested tags / resources / sv / work_mode_infos and the remaining computed fields, got: ${jsonencode(local.all_zones)}"
  }
}

run "read_filtered_zones" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_teo_zones_1217_01.by_zone_name.id) > 0
    error_message = "the exact zone-name filtered query should produce a non-empty random id token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_zones_1217_01.by_zone_name_fuzzy.id) > 0
    error_message = "the fuzzy zone-name filtered query should produce a non-empty random id token"
  }

  # The configured query inputs must be echoed back in state.
  assert {
    condition = (
      length(data.tencentcloud_teo_zones_1217_01.by_zone_name.filters) == 1 &&
      data.tencentcloud_teo_zones_1217_01.by_zone_name.filters[0].name == "zone-name" &&
      data.tencentcloud_teo_zones_1217_01.by_zone_name.filters[0].values == tolist([local.filter_zone_name]) &&
      data.tencentcloud_teo_zones_1217_01.by_zone_name.filters[0].fuzzy == false
    )
    error_message = "the exact filter (name = zone-name, values = [${local.filter_zone_name}], fuzzy = false) should be preserved in state"
  }

  assert {
    condition = (
      length(data.tencentcloud_teo_zones_1217_01.by_zone_name_fuzzy.filters) == 1 &&
      data.tencentcloud_teo_zones_1217_01.by_zone_name_fuzzy.filters[0].name == "zone-name" &&
      data.tencentcloud_teo_zones_1217_01.by_zone_name_fuzzy.filters[0].fuzzy == true
    )
    error_message = "the fuzzy filter (name = zone-name, fuzzy = true) should be preserved in state"
  }

  # The exact zone-name filter must return exactly the queried site.
  assert {
    condition     = length(local.by_zone_name_zones) == 1
    error_message = "the exact zone-name filter for site ${local.filter_zone_name} should return exactly one site, got ${length(local.by_zone_name_zones)}: ${jsonencode(local.by_zone_name_ids)}"
  }

  assert {
    condition = alltrue([
      for z in local.by_zone_name_zones : z.zone_name == local.filter_zone_name
    ])
    error_message = "the exact zone-name filter should return only the site named ${local.filter_zone_name}, got: ${jsonencode(output.by_zone_name_zone_names)}"
  }

  # The filtered site must be one of the sites in the unfiltered result, with an
  # identical zone_id in both reads (real cloud consistency).
  assert {
    condition = alltrue([
      for id in local.by_zone_name_ids : contains(local.all_zone_ids, id)
    ])
    error_message = "the exact filtered site id ${jsonencode(local.by_zone_name_ids)} should also appear in the unfiltered result ${jsonencode(local.all_zone_ids)}"
  }

  # The fuzzy zone-name filter is a superset of the exact match: it must
  # contain every site returned by the exact filter.
  assert {
    condition = alltrue([
      for id in local.by_zone_name_ids : contains(local.fuzzy_zone_name_ids, id)
    ])
    error_message = "the fuzzy zone-name filter result ${jsonencode(local.fuzzy_zone_name_ids)} should contain the exact match ${jsonencode(local.by_zone_name_ids)}"
  }
}

run "read_sorted_zones" {
  command = apply

  assert {
    condition     = length(data.tencentcloud_teo_zones_1217_01.sorted_asc.id) > 0
    error_message = "the asc sorted query should produce a non-empty random id token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_zones_1217_01.sorted_desc.id) > 0
    error_message = "the desc sorted query should produce a non-empty random id token"
  }

  # order / direction inputs must be preserved in state.
  assert {
    condition = (
      data.tencentcloud_teo_zones_1217_01.sorted_asc.order == "zone-name" &&
      data.tencentcloud_teo_zones_1217_01.sorted_asc.direction == "asc" &&
      data.tencentcloud_teo_zones_1217_01.sorted_desc.order == "zone-name" &&
      data.tencentcloud_teo_zones_1217_01.sorted_desc.direction == "desc"
    )
    error_message = "the configured order (zone-name) and direction (asc / desc) should be preserved in state"
  }

  # Sorting by zone-name asc must return the zone names in ascending order.
  assert {
    condition     = jsonencode(local.asc_zone_names) == jsonencode(sort(local.asc_zone_names))
    error_message = "order = zone-name / direction = asc should return zone names sorted ascending, got: ${jsonencode(local.asc_zone_names)}"
  }

  # Sorting by zone-name desc must return the zone names in descending order.
  assert {
    condition     = jsonencode(local.desc_zone_names) == jsonencode(reverse(sort(local.desc_zone_names)))
    error_message = "order = zone-name / direction = desc should return zone names sorted descending, got: ${jsonencode(local.desc_zone_names)}"
  }

  # asc and desc must cover the same set of sites (same zone_id set as the
  # unfiltered query).
  assert {
    condition = jsonencode(sort([for z in data.tencentcloud_teo_zones_1217_01.sorted_asc.zones : z.zone_id])) == jsonencode(sort(local.all_zone_ids))
    error_message = "the asc sorted query should return the same site set as the unfiltered query, asc: ${jsonencode([for z in data.tencentcloud_teo_zones_1217_01.sorted_asc.zones : z.zone_id])}, unfiltered: ${jsonencode(local.all_zone_ids)}"
  }

  assert {
    condition = jsonencode(sort([for z in data.tencentcloud_teo_zones_1217_01.sorted_desc.zones : z.zone_id])) == jsonencode(sort([for z in data.tencentcloud_teo_zones_1217_01.sorted_asc.zones : z.zone_id]))
    error_message = "the desc sorted query should return the same site set as the asc sorted query, asc: ${jsonencode([for z in data.tencentcloud_teo_zones_1217_01.sorted_asc.zones : z.zone_id])}, desc: ${jsonencode([for z in data.tencentcloud_teo_zones_1217_01.sorted_desc.zones : z.zone_id])}"
  }
}

run "requery_is_stable" {
  command = apply

  # Second apply re-runs Read against the real cloud (the data source has no
  # mutable argument, so there is no Update path - this run covers read
  # stability / idempotency of the repeated query instead).
  assert {
    condition     = length(data.tencentcloud_teo_zones_1217_01.all.id) > 0
    error_message = "a repeated Read should still produce a non-empty random id token"
  }

  assert {
    condition     = length(data.tencentcloud_teo_zones_1217_01.by_zone_name.id) > 0
    error_message = "a repeated filtered Read should still produce a non-empty random id token"
  }

  # The site id set returned by the unfiltered query must be stable across the
  # two reads.
  assert {
    condition     = jsonencode(local.all_zone_ids) == jsonencode(run.read_unfiltered_zones.all_zone_ids)
    error_message = "a repeated Read should return the same zone_id set, first: ${jsonencode(run.read_unfiltered_zones.all_zone_ids)}, now: ${jsonencode(local.all_zone_ids)}"
  }

  # The exact zone-name filter must keep returning exactly the queried site.
  assert {
    condition = (
      length(local.by_zone_name_zones) == 1 &&
      local.by_zone_name_zones[0].zone_name == local.filter_zone_name
    )
    error_message = "a repeated exact zone-name filter should still return exactly the site ${local.filter_zone_name}, got: ${jsonencode(output.by_zone_name_zone_names)}"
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

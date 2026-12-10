# Online tests for the tencentcloud_alb_zones data source
# (ALB v2025-10-30: DescribeZones, framework stack).
#
# No mock override: every run queries the real cloud, so the assertions check
# the values produced by DescribeZones and written into state.
#
# Authoritative shape (provider schema):
#   * no configurable argument at all — DescribeZones takes no request
#     parameter, the data source enumerates the zones of the current region;
#   * computed `id` — random token generated at read time;
#   * computed `zones` — list of object{local_name, zone_id, zone_status}.
#
# The data source is read-only (no Create/Update/Delete): the lifecycle
# coverage is Read plus a second apply that re-reads the cloud (refresh) and
# must return the same zone set. Nothing is created remotely, so terraform
# test teardown is a no-op and the case leaves no residue.

run "read_alb_zones" {
  command = apply

  # (1) the resource id must be non-empty: it is a random token built at read
  # time, so a non-empty value proves Read ran and persisted state.
  assert {
    condition     = length(data.tencentcloud_alb_zones.all.id) > 0
    error_message = "the data source id (random token generated at read time) should not be empty"
  }

  # The computed zones list must be a non-null list (an empty region is a
  # legitimate answer, but null would mean the field was never written).
  assert {
    condition     = data.tencentcloud_alb_zones.all.zones != null
    error_message = "zones should be a non-null list after Read"
  }

  # (2) readback of the queried fields: every element returned by the real
  # cloud must carry a non-empty zone_id / local_name / zone_status, and the
  # projections over the nested attributes must agree with the list length.
  assert {
    condition = alltrue([
      for z in data.tencentcloud_alb_zones.all.zones :
      length(z.zone_id) > 0 && length(z.local_name) > 0 && length(z.zone_status) > 0
    ])
    error_message = "every zone should expose a non-empty zone_id, local_name and zone_status, got: ${jsonencode(data.tencentcloud_alb_zones.all.zones)}"
  }

  assert {
    condition = length(output.zone_ids) == length(data.tencentcloud_alb_zones.all.zones) && length(output.zone_local_names) == length(data.tencentcloud_alb_zones.all.zones) && length(output.zone_statuses) == length(data.tencentcloud_alb_zones.all.zones) && output.zone_count == length(data.tencentcloud_alb_zones.all.zones)
    error_message = "the zone_id / local_name / zone_status projections should all cover every element of zones"
  }

  # Zone ids are the stable identity of a zone: they must be unique inside the
  # region and follow the documented "<region>-<number>" cloud naming.
  assert {
    condition = length(distinct(output.zone_ids)) == length(output.zone_ids)
    error_message = "zone_id values should be unique, got: ${jsonencode(output.zone_ids)}"
  }

  assert {
    condition = alltrue([
      for id in output.zone_ids : can(regex("^[a-z0-9]+(-[a-z0-9]+)+$", id))
    ])
    error_message = "every zone_id should be a cloud availability zone id such as ap-guangzhou-3, got: ${jsonencode(output.zone_ids)}"
  }

  # A region able to serve ALB must expose at least one availability zone;
  # an empty result would make the data source useless for referencing zones.
  assert {
    condition     = length(data.tencentcloud_alb_zones.all.zones) > 0
    error_message = "DescribeZones should return at least one availability zone in region ${var.region}, got an empty list"
  }
}

run "reread_alb_zones" {
  command = apply

  # Second apply re-runs Read against the real cloud (the data source has no
  # configurable argument, so there is no update path — this run covers the
  # refresh/read-stability behaviour).
  assert {
    condition     = data.tencentcloud_alb_zones.all.zones != null && length(data.tencentcloud_alb_zones.all.zones) > 0
    error_message = "a repeated Read should still return a non-empty zones list"
  }

  # The availability zone list of a region is stable: the repeated query must
  # return exactly the same zone ids as the first run.
  assert {
    condition     = jsonencode(output.zone_ids) == jsonencode(run.read_alb_zones.zone_ids)
    error_message = "a repeated Read should return the same zone_id list, first: ${jsonencode(run.read_alb_zones.zone_ids)}, now: ${jsonencode(output.zone_ids)}"
  }

  # The id is a random token regenerated on each Read: it must still be
  # non-empty (and is expected to differ from the previous read).
  assert {
    condition     = length(data.tencentcloud_alb_zones.all.id) > 0
    error_message = "the data source id (random token) should not be empty after a repeated Read"
  }

  assert {
    condition = alltrue([
      for z in data.tencentcloud_alb_zones.all.zones :
      length(z.zone_id) > 0 && length(z.local_name) > 0 && length(z.zone_status) > 0
    ])
    error_message = "every zone should still expose a non-empty zone_id, local_name and zone_status after a repeated Read, got: ${jsonencode(data.tencentcloud_alb_zones.all.zones)}"
  }
}

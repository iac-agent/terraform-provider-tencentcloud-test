# Online tests for the tencentcloud_alb_zones data source
# (DescribeZones, alb v2025-10-30).
#
# No override_data / mock values are used: each run block applies the data
# block against the real cloud API and asserts the actual DescribeZones
# response. The API takes no request parameters and is a pure read, so
# nothing is created or destroyed in the account.

run "query_alb_zones" {
  command = apply

  # --- state id: provider-minted random token (resource_id = fwHelper.BuildToken()) ---
  assert {
    condition     = data.tencentcloud_alb_zones.this.id != null && data.tencentcloud_alb_zones.this.id != ""
    error_message = "data source id should be a non-empty provider-minted token, got: ${data.tencentcloud_alb_zones.this.id}"
  }

  # --- the region must expose at least one ALB availability zone ---
  assert {
    condition     = length(data.tencentcloud_alb_zones.this.zones) > 0
    error_message = "DescribeZones should return at least one availability zone in the current region, got an empty list"
  }

  # --- every zone item exposes all three response fields ---
  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_zones.this.zones :
      can(item.zone_id) && can(item.local_name) && can(item.zone_status)
    ])
    error_message = "every zone item should expose zone_id, local_name and zone_status attributes"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_zones.this.zones :
      item.zone_id != null && item.zone_id != ""
    ])
    error_message = "every zone item should carry a non-empty zone_id, got: ${jsonencode([for item in data.tencentcloud_alb_zones.this.zones : item.zone_id])}"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_zones.this.zones :
      item.local_name != null && item.local_name != ""
    ])
    error_message = "every zone item should carry a non-empty local_name, got: ${jsonencode([for item in data.tencentcloud_alb_zones.this.zones : item.local_name])}"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_zones.this.zones :
      item.zone_status != null && item.zone_status != ""
    ])
    error_message = "every zone item should carry a non-empty zone_status, got: ${jsonencode([for item in data.tencentcloud_alb_zones.this.zones : item.zone_status])}"
  }

  # --- zone ids are distinct (one object per availability zone) ---
  assert {
    condition = length(distinct([
      for item in data.tencentcloud_alb_zones.this.zones :
      item.zone_id
    ])) == length(data.tencentcloud_alb_zones.this.zones)
    error_message = "each availability zone should appear exactly once in zones, got: ${jsonencode([for item in data.tencentcloud_alb_zones.this.zones : item.zone_id])}"
  }

  # --- outputs resolve from the data source attributes ---
  assert {
    condition     = output.alb_zones_id == data.tencentcloud_alb_zones.this.id && output.alb_zone_count == length(data.tencentcloud_alb_zones.this.zones)
    error_message = "outputs should resolve from the data source attributes"
  }

  assert {
    condition     = length(output.alb_zone_ids) == length(data.tencentcloud_alb_zones.this.zones)
    error_message = "splat expression over zones[*].zone_id should resolve against the schema"
  }
}

run "repeat_query_is_stable" {
  command = apply

  # Re-reading the same parameterless query must yield a fresh random token id
  # but an identical availability zone set (the zone list is stable within the
  # same region).
  assert {
    condition     = data.tencentcloud_alb_zones.this.id != "" && data.tencentcloud_alb_zones.this.id != run.query_alb_zones.alb_zones_id
    error_message = "a repeated query should mint a fresh non-empty random token id, got: ${data.tencentcloud_alb_zones.this.id} (previous: ${run.query_alb_zones.alb_zones_id})"
  }

  assert {
    condition     = length(data.tencentcloud_alb_zones.this.zones) == run.query_alb_zones.alb_zone_count
    error_message = "a repeated query should return the same number of availability zones, expected ${run.query_alb_zones.alb_zone_count}, got: ${length(data.tencentcloud_alb_zones.this.zones)}"
  }

  assert {
    condition     = jsonencode(sort([for item in data.tencentcloud_alb_zones.this.zones : item.zone_id])) == jsonencode(run.query_alb_zones.alb_zone_ids)
    error_message = "a repeated query should return the same zone id set, expected ${jsonencode(run.query_alb_zones.alb_zone_ids)}, got: ${jsonencode(sort([for item in data.tencentcloud_alb_zones.this.zones : item.zone_id]))}"
  }

  assert {
    condition = alltrue([
      for item in data.tencentcloud_alb_zones.this.zones :
      item.local_name != null && item.local_name != "" && item.zone_status != null && item.zone_status != ""
    ])
    error_message = "every availability zone should still expose non-empty local_name and zone_status on the repeated query"
  }
}

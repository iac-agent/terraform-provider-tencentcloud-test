# Online tests for tencentcloud_teo_origin_group_1215
# (DescribeOriginGroup, TEO v2022-09-01).
#
# The data source is read-only and takes no override/mock: every assertion below
# is checked against the value returned by the real cloud API at apply time.
# To have a known cloud object to query, the case creates its own origin group
# (tencentcloud_teo_origin_group) inside the given site first, then reads it
# back through the data source.
#
# Covered here:
#   - Read (unfiltered): `id` random token non-empty, zone_id echoed back,
#     origin_groups list readable and containing the freshly created group with
#     its group_id / name / type / records[].record / type / weight / record_id;
#   - Read (filters): origin-group-name exact filter and origin-group-id filter
#     both return exactly the created group (filters kept in state);
#   - Update + Read (second run): the origin group name is changed in place
#     (name is Optional and not ForceNew) and the filtered read observes the new
#     name from the cloud;
#   - Full destroyability: `terraform test` destroys the origin group at
#     teardown; the site supplied via var.zone_id is only a container.

run "read_origin_groups_online" {
  command = apply

  # The state id is a random token generated at read time, never empty.
  assert {
    condition     = data.tencentcloud_teo_origin_group_1215.all_groups.id != ""
    error_message = "id should be a non-empty random token generated at read time"
  }

  assert {
    condition     = data.tencentcloud_teo_origin_group_1215.by_name.id != ""
    error_message = "the name-filtered query should also produce a non-empty random token"
  }

  assert {
    condition     = data.tencentcloud_teo_origin_group_1215.by_id.id != ""
    error_message = "the id-filtered query should also produce a non-empty random token"
  }

  # The configured query input must be echoed back from the config.
  assert {
    condition     = data.tencentcloud_teo_origin_group_1215.all_groups.zone_id == var.zone_id
    error_message = "zone_id should be the queried site ID, got: ${data.tencentcloud_teo_origin_group_1215.all_groups.zone_id}"
  }

  # The origin group created by this case must exist with a non-empty cloud ID
  # and its configured name.
  assert {
    condition     = tencentcloud_teo_origin_group.example-tfagentflow.origin_group_id != ""
    error_message = "the origin group created by the case should have a non-empty origin_group_id"
  }

  assert {
    condition     = tencentcloud_teo_origin_group.example-tfagentflow.name == local.name
    error_message = "the created origin group should carry the configured name ${local.name}, got: ${tencentcloud_teo_origin_group.example-tfagentflow.name}"
  }

  # origin_groups is a Computed list returned by the real DescribeOriginGroup.
  assert {
    condition     = can(length(local.all_groups)) && length(local.all_groups) >= 1
    error_message = "the unfiltered query of site ${var.zone_id} should return at least the origin group created by the case, got ${try(length(local.all_groups), -1)}"
  }

  # Every returned origin group must carry a non-empty group_id, a non-empty
  # name and a documented type.
  assert {
    condition = alltrue([
      for g in local.all_groups :
      g.group_id != "" && g.name != "" && contains(["GENERAL", "HTTP"], g.type)
    ])
    error_message = "every origin group should carry a non-empty group_id / name and a documented type (GENERAL or HTTP), got: ${jsonencode([for g in local.all_groups : { group_id = g.group_id, name = g.name, type = g.type }])}"
  }

  # The created origin group must be part of the unfiltered result, with the
  # fields this case configured read back from the cloud.
  assert {
    condition = alltrue([
      for g in local.all_groups :
      g.group_id != tencentcloud_teo_origin_group.example-tfagentflow.origin_group_id ||
      (
        g.name == local.name &&
        g.type == local.group_type &&
        length(g.records) == 1 &&
        g.records[0].record == local.record_value &&
        g.records[0].type == "IP_DOMAIN" &&
        g.records[0].weight == local.record_weight &&
        g.records[0].record_id != ""
      )
    ])
    error_message = "the origin group created by the case should appear in the unfiltered result with name=${local.name}, type=${local.group_type}, record=${local.record_value}, weight=${local.record_weight}, got: ${jsonencode([for g in local.all_groups : { group_id = g.group_id, name = g.name, type = g.type, records = g.records }])}"
  }

  # The id-filtered query must return exactly the created group.
  assert {
    condition = (
      length(local.id_groups) == 1 &&
      local.id_groups[0].group_id == tencentcloud_teo_origin_group.example-tfagentflow.origin_group_id &&
      local.id_groups[0].name == local.name
    )
    error_message = "the origin-group-id filter should return exactly the created origin group, got: ${jsonencode([for g in local.id_groups : { group_id = g.group_id, name = g.name }])}"
  }

  # The name-filtered query must return exactly the created group as well.
  assert {
    condition = (
      length(local.name_groups) == 1 &&
      local.name_groups[0].group_id == tencentcloud_teo_origin_group.example-tfagentflow.origin_group_id &&
      local.name_groups[0].name == local.name
    )
    error_message = "the origin-group-name filter should return exactly the created origin group, got: ${jsonencode([for g in local.name_groups : { group_id = g.group_id, name = g.name }])}"
  }

  # The computed nested fields (records / references / timestamps / host_header)
  # must be readable on every returned origin group.
  assert {
    condition = alltrue([
      for g in local.all_groups :
      can(length(g.records)) &&
      alltrue([for r in g.records : can(r.record) && can(r.type) && can(r.record_id) && can(r.weight) && can(r.private) && can(length(r.private_parameters))]) &&
      can(length(g.references)) &&
      alltrue([for ref in g.references : can(ref.instance_type) && can(ref.instance_id) && can(ref.instance_name) && can(ref.zone_id) && can(ref.zone_name) && can(ref.alias_zone_name)]) &&
      can(g.create_time) && can(g.update_time) && can(g.host_header)
    ])
    error_message = "every origin group should expose readable nested records / references / timestamps / host_header, got: ${jsonencode(local.all_groups)}"
  }
}

# Second run: `name` is Optional and not ForceNew, so overriding the name
# prefix updates the origin group in place; the name-filtered read must then
# observe the new name returned by the cloud.
run "update_then_read_new_name" {
  command = apply

  variables {
    origin_group_name_prefix = "tfagentflow-og-v2"
  }

  assert {
    condition     = data.tencentcloud_teo_origin_group_1215.by_name.id != ""
    error_message = "the filtered read after update should produce a non-empty random token"
  }

  assert {
    condition     = tencentcloud_teo_origin_group.example-tfagentflow.name == local.name && local.name != ""
    error_message = "the updated origin group should carry the new name ${local.name}, got: ${tencentcloud_teo_origin_group.example-tfagentflow.name}"
  }

  assert {
    condition = (
      length(local.name_groups) == 1 &&
      local.name_groups[0].group_id == tencentcloud_teo_origin_group.example-tfagentflow.origin_group_id &&
      local.name_groups[0].name == tencentcloud_teo_origin_group.example-tfagentflow.name
    )
    error_message = "the name-filtered read should return exactly the updated origin group with the new name, got: ${jsonencode([for g in local.name_groups : { group_id = g.group_id, name = g.name }])}"
  }

  assert {
    condition = alltrue([
      for g in local.all_groups :
      g.group_id != tencentcloud_teo_origin_group.example-tfagentflow.origin_group_id ||
      g.name == tencentcloud_teo_origin_group.example-tfagentflow.name
    ])
    error_message = "the unfiltered read after update should report the new name for the origin group created by the case, got: ${jsonencode([for g in local.all_groups : { group_id = g.group_id, name = g.name }])}"
  }

  assert {
    condition = (
      length(local.id_groups) == 1 &&
      local.id_groups[0].group_id == tencentcloud_teo_origin_group.example-tfagentflow.origin_group_id &&
      local.id_groups[0].name == tencentcloud_teo_origin_group.example-tfagentflow.name
    )
    error_message = "the origin-group-id filter should still return the updated origin group, got: ${jsonencode([for g in local.id_groups : { group_id = g.group_id, name = g.name }])}"
  }
}

# Online tests for the tencentcloud_cetcd_instances data source
# (DescribeEtcdInstances, cetcd v2022-03-25).
#
# No override_data / mock values are used: every run block applies the data
# blocks against the REAL cloud API and asserts the actual response.
#
# All four data sources in main.tf are read in every run block (they are part
# of the same configuration), so each run asserts on the ones it is named for.
# The filtered reads derive their values from the unfiltered read `all`:
#   - account owns etcd instances -> filtered results are cross-checked against
#                                    `all` (non-circular: two different query
#                                    paths must agree on the same instance ids);
#   - account owns none           -> every read must return an EMPTY list (no
#                                    null, no error) for the placeholder.
#
# DescribeEtcdInstances is read-only; nothing is created, so `terraform test`
# leaves no residue and no deletion protection is touched.

run "query_all_etcd_instances" {
  command = apply

  # --- identity of the read ---
  assert {
    condition     = data.tencentcloud_cetcd_instances.all.id != null && data.tencentcloud_cetcd_instances.all.id != ""
    error_message = "the data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_cetcd_instances.all.id}"
  }

  # --- query inputs are omitted => stay null in state ---
  assert {
    condition     = data.tencentcloud_cetcd_instances.all.instance_ids == null && data.tencentcloud_cetcd_instances.all.filters == null
    error_message = "instance_ids / filters should stay null when omitted from the configuration"
  }

  # --- query outputs: etcds is always a list (empty, never null) ---
  assert {
    condition     = data.tencentcloud_cetcd_instances.all.etcds != null
    error_message = "etcds should be a list (possibly empty), not null"
  }

  # --- every returned instance carries a usable identity and well-formed fields ---
  assert {
    condition = alltrue([
      for e in data.tencentcloud_cetcd_instances.all.etcds :
      e.instance_id != null && startswith(coalesce(e.instance_id, ""), "etcd-")
    ])
    error_message = "every returned etcd instance should carry a non-empty instance_id in the form etcd-xxxxxxxx, got: ${jsonencode([for e in data.tencentcloud_cetcd_instances.all.etcds : e.instance_id])}"
  }

  assert {
    condition = alltrue([
      for e in data.tencentcloud_cetcd_instances.all.etcds :
      e.members != null
    ])
    error_message = "every returned etcd instance should expose members as a list (possibly empty)"
  }

  assert {
    condition = alltrue(flatten([
      for e in data.tencentcloud_cetcd_instances.all.etcds : [
        for m in e.members : m.name != null && m.name != "" && m.zone != null && m.zone != "" && m.status != null && m.status != ""
      ]
    ]))
    error_message = "every returned etcd member should carry a non-empty name / zone / status"
  }

  assert {
    condition = alltrue([
      for e in data.tencentcloud_cetcd_instances.all.etcds :
      e.status != null && e.status != "" && e.version != null && e.version != ""
    ])
    error_message = "every returned etcd instance should carry a non-empty status and version, got: ${jsonencode([for e in data.tencentcloud_cetcd_instances.all.etcds : { id = e.instance_id, status = e.status, version = e.version }])}"
  }

  # --- all returned instance ids are distinct (pagination did not duplicate) ---
  assert {
    condition = (
      length(data.tencentcloud_cetcd_instances.all.etcds) ==
      length(distinct([for e in data.tencentcloud_cetcd_instances.all.etcds : e.instance_id]))
    )
    error_message = "the paginated DescribeEtcdInstances loop must not return duplicate instance ids, got: ${jsonencode([for e in data.tencentcloud_cetcd_instances.all.etcds : e.instance_id])}"
  }
}

run "query_by_instance_ids" {
  command = apply

  assert {
    condition     = data.tencentcloud_cetcd_instances.by_instance_ids.id != null && data.tencentcloud_cetcd_instances.by_instance_ids.id != ""
    error_message = "by_instance_ids data source id should be a non-empty random token, got: ${data.tencentcloud_cetcd_instances.by_instance_ids.id}"
  }

  # --- the configured input is echoed back into state unchanged ---
  assert {
    condition     = data.tencentcloud_cetcd_instances.by_instance_ids.instance_ids == tolist([local.sample_instance_id])
    error_message = "instance_ids should keep the configured value [${local.sample_instance_id}], got: ${jsonencode(data.tencentcloud_cetcd_instances.by_instance_ids.instance_ids)}"
  }

  assert {
    condition     = data.tencentcloud_cetcd_instances.by_instance_ids.filters == null
    error_message = "filters should stay null when only instance_ids is configured"
  }

  # --- cross-check against the unfiltered read ---
  # account has instances -> exactly the queried one comes back;
  # account has none      -> a syntactically valid placeholder matches nothing.
  assert {
    condition = (
      length(data.tencentcloud_cetcd_instances.by_instance_ids.etcds) ==
      (local.first_instance_id != "" ? 1 : 0)
    )
    error_message = "instance_ids query should return exactly ${local.first_instance_id != "" ? 1 : 0} instance(s) for ${local.sample_instance_id}, got ${length(data.tencentcloud_cetcd_instances.by_instance_ids.etcds)}"
  }

  assert {
    condition = alltrue([
      for e in data.tencentcloud_cetcd_instances.by_instance_ids.etcds :
      e.instance_id == local.sample_instance_id
    ])
    error_message = "every returned instance must match the queried instance_id ${local.sample_instance_id}, got: ${jsonencode([for e in data.tencentcloud_cetcd_instances.by_instance_ids.etcds : e.instance_id])}"
  }

  # --- the returned record agrees with the same record from the unfiltered read ---
  assert {
    condition = (
      local.first_instance_id == "" ||
      (
        data.tencentcloud_cetcd_instances.by_instance_ids.etcds[0].instance_id == local.first_etcd.instance_id &&
        data.tencentcloud_cetcd_instances.by_instance_ids.etcds[0].vpc_id == local.first_etcd.vpc_id &&
        data.tencentcloud_cetcd_instances.by_instance_ids.etcds[0].status == local.first_etcd.status
      )
    )
    error_message = "the instance returned by the instance_ids query must match the same instance from the unfiltered read"
  }
}

run "query_by_instance_id_filter" {
  command = apply

  assert {
    condition     = data.tencentcloud_cetcd_instances.by_instance_id_filter.id != null && data.tencentcloud_cetcd_instances.by_instance_id_filter.id != ""
    error_message = "by_instance_id_filter data source id should be a non-empty random token, got: ${data.tencentcloud_cetcd_instances.by_instance_id_filter.id}"
  }

  # --- the nested filters input is echoed back into state unchanged ---
  assert {
    condition     = data.tencentcloud_cetcd_instances.by_instance_id_filter.filters[0].name == "instance-id"
    error_message = "filters[0].name should keep the configured value instance-id, got: ${data.tencentcloud_cetcd_instances.by_instance_id_filter.filters[0].name}"
  }

  assert {
    condition     = data.tencentcloud_cetcd_instances.by_instance_id_filter.filters[0].values == tolist([local.sample_instance_id])
    error_message = "filters[0].values should keep the configured value [${local.sample_instance_id}], got: ${jsonencode(data.tencentcloud_cetcd_instances.by_instance_id_filter.filters[0].values)}"
  }

  assert {
    condition     = data.tencentcloud_cetcd_instances.by_instance_id_filter.instance_ids == null
    error_message = "instance_ids should stay null when only filters is configured"
  }

  # --- the filter path must agree with the instance_ids path ---
  assert {
    condition = (
      length(data.tencentcloud_cetcd_instances.by_instance_id_filter.etcds) ==
      length(data.tencentcloud_cetcd_instances.by_instance_ids.etcds)
    )
    error_message = "filters[name=instance-id] and instance_ids must return the same number of instances, got filter=${length(data.tencentcloud_cetcd_instances.by_instance_id_filter.etcds)} ids=${length(data.tencentcloud_cetcd_instances.by_instance_ids.etcds)}"
  }

  assert {
    condition = alltrue([
      for e in data.tencentcloud_cetcd_instances.by_instance_id_filter.etcds :
      e.instance_id == local.sample_instance_id
    ])
    error_message = "every instance returned by the instance-id filter must match ${local.sample_instance_id}, got: ${jsonencode([for e in data.tencentcloud_cetcd_instances.by_instance_id_filter.etcds : e.instance_id])}"
  }
}

run "query_by_vpc_id_filter" {
  command = apply

  assert {
    condition     = data.tencentcloud_cetcd_instances.by_vpc_id_filter.id != null && data.tencentcloud_cetcd_instances.by_vpc_id_filter.id != ""
    error_message = "by_vpc_id_filter data source id should be a non-empty random token, got: ${data.tencentcloud_cetcd_instances.by_vpc_id_filter.id}"
  }

  assert {
    condition     = data.tencentcloud_cetcd_instances.by_vpc_id_filter.filters[0].name == "vpc-id"
    error_message = "filters[0].name should keep the configured value vpc-id, got: ${data.tencentcloud_cetcd_instances.by_vpc_id_filter.filters[0].name}"
  }

  assert {
    condition     = data.tencentcloud_cetcd_instances.by_vpc_id_filter.filters[0].values == tolist([local.sample_vpc_id])
    error_message = "filters[0].values should keep the configured value [${local.sample_vpc_id}], got: ${jsonencode(data.tencentcloud_cetcd_instances.by_vpc_id_filter.filters[0].values)}"
  }

  # --- cross-check against the unfiltered read: the vpc-id filter must return
  #     exactly the instances of that VPC (0 when the placeholder is used) ---
  assert {
    condition = (
      length(data.tencentcloud_cetcd_instances.by_vpc_id_filter.etcds) ==
      length([
        for e in data.tencentcloud_cetcd_instances.all.etcds :
        e if coalesce(e.vpc_id, "") == local.sample_vpc_id
      ])
    )
    error_message = "the vpc-id filter result must match the instances of that VPC in the unfiltered read, got filtered=${length(data.tencentcloud_cetcd_instances.by_vpc_id_filter.etcds)}"
  }

  assert {
    condition = alltrue([
      for e in data.tencentcloud_cetcd_instances.by_vpc_id_filter.etcds :
      coalesce(e.vpc_id, "") == local.sample_vpc_id
    ])
    error_message = "every instance returned by the vpc-id filter must belong to ${local.sample_vpc_id}, got: ${jsonencode([for e in data.tencentcloud_cetcd_instances.by_vpc_id_filter.etcds : e.vpc_id])}"
  }
}

run "query_repeatability" {
  command = apply

  # --- a second independent read of the same query must be consistent ---
  assert {
    condition     = data.tencentcloud_cetcd_instances.all_again.id != null && data.tencentcloud_cetcd_instances.all_again.id != ""
    error_message = "the repeated data source id should be a non-empty random token, got: ${data.tencentcloud_cetcd_instances.all_again.id}"
  }

  assert {
    condition = (
      length(data.tencentcloud_cetcd_instances.all_again.etcds) ==
      length(data.tencentcloud_cetcd_instances.all.etcds)
    )
    error_message = "two consecutive unfiltered reads must return the same number of instances, got ${length(data.tencentcloud_cetcd_instances.all_again.etcds)} vs ${length(data.tencentcloud_cetcd_instances.all.etcds)}"
  }

  assert {
    condition = (
      [for e in data.tencentcloud_cetcd_instances.all.etcds : e.instance_id] ==
      [for e in data.tencentcloud_cetcd_instances.all_again.etcds : e.instance_id]
    )
    error_message = "two consecutive unfiltered reads must return the same instance ids in the same order, got: ${jsonencode([for e in data.tencentcloud_cetcd_instances.all_again.etcds : e.instance_id])}"
  }

  # --- the filtered reads remain consistent across the rerun as well ---
  assert {
    condition = (
      length(data.tencentcloud_cetcd_instances.by_instance_ids.etcds) ==
      length(data.tencentcloud_cetcd_instances.by_instance_id_filter.etcds)
    )
    error_message = "instance_ids and instance-id filter queries must stay consistent on the repeated read"
  }
}

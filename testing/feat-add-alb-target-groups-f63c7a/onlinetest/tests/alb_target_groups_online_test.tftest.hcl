# Online test for the tencentcloud_alb_target_groups data source
# (DescribeTargetGroups, ALB v2025-10-30).
#
# No override_data and no mock here: `terraform test` runs against the real
# cloud, so every assert below checks values returned by the DescribeTargetGroups
# call of the executing account (and the NextToken paging + flattening done by
# the data source).
#
# The data source is read-only, so the configuration creates nothing and
# `terraform test` has nothing to destroy: no residue is left in the account and
# no pre-existing resource is created, modified or deleted.
#
# Required inputs: var.target_group_id (an existing ALB target group of the
# executing account, format lbtg-xxxxxxxx) and var.region. The name / VPC based
# filters are derived from the real response of the by-id read in main.tf.

run "query_all_target_groups" {
  command = apply

  # --- state id: a random token generated at read time (fwHelper.BuildToken) ---
  assert {
    condition     = data.tencentcloud_alb_target_groups.all.id != "" && data.tencentcloud_alb_target_groups.all.id != null
    error_message = "the data source id should be the non-empty random token generated at read time, got: ${data.tencentcloud_alb_target_groups.all.id}"
  }

  assert {
    condition     = can(regex("^[A-Za-z0-9+/]{16,}={0,2}$", data.tencentcloud_alb_target_groups.all.id))
    error_message = "the id should be a base64 token (BuildToken), got: ${data.tencentcloud_alb_target_groups.all.id}"
  }

  # --- the omitted query inputs stay null in state (pure list query) ---
  assert {
    condition     = data.tencentcloud_alb_target_groups.all.filters == null && data.tencentcloud_alb_target_groups.all.target_group_ids == null
    error_message = "filters and target_group_ids were not configured and should stay null in state, got: ${jsonencode([data.tencentcloud_alb_target_groups.all.filters, data.tencentcloud_alb_target_groups.all.target_group_ids])}"
  }

  # --- the target group list really comes from the cloud ---
  assert {
    condition     = length(data.tencentcloud_alb_target_groups.all.target_groups) > 0
    error_message = "DescribeTargetGroups should return at least one target group in ${var.region}; the case needs an account that already owns a target group"
  }

  assert {
    condition = alltrue([
      for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.target_group_id != null && can(regex("^lbtg-[0-9A-Za-z]{8}$", tg.target_group_id))
    ])
    error_message = "every target_group_id should be lbtg- followed by 8 alphanumeric characters, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.target_group_id])}"
  }

  # The injected target group must be part of the complete (internally paged) list.
  assert {
    condition     = contains([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.target_group_id], var.target_group_id)
    error_message = "the paged list query should contain the injected target group ${var.target_group_id}, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.target_group_id])}"
  }

  assert {
    condition = alltrue([
      for tg in data.tencentcloud_alb_target_groups.all.target_groups :
      tg.target_group_status == null || contains(["Provisioning", "ProvisionFailed", "Active", "Configuring"], tg.target_group_status)
    ])
    error_message = "target_group_status should be one of Provisioning/ProvisionFailed/Active/Configuring, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.target_group_status])}"
  }

  assert {
    condition = alltrue([
      for tg in data.tencentcloud_alb_target_groups.all.target_groups :
      tg.protocol == null || contains(["HTTP", "HTTPS", "GRPC", "GRPCS"], tg.protocol)
    ])
    error_message = "protocol should be one of HTTP/HTTPS/GRPC/GRPCS, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.protocol])}"
  }

  assert {
    condition = alltrue([
      for tg in data.tencentcloud_alb_target_groups.all.target_groups :
      tg.target_type == null || tg.target_type == "Instance"
    ])
    error_message = "target_type should be Instance (the only documented value), got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.target_type])}"
  }

  assert {
    condition = alltrue([
      for tg in data.tencentcloud_alb_target_groups.all.target_groups :
      tg.vpc_id == null || can(regex("^vpc-[0-9A-Za-z]{8}$", tg.vpc_id))
    ])
    error_message = "vpc_id should be vpc- followed by 8 alphanumeric characters, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.vpc_id])}"
  }

  # --- timestamps are ISO 8601 when present ---
  assert {
    condition = alltrue([
      for tg in data.tencentcloud_alb_target_groups.all.target_groups :
      tg.create_time == null || can(regex("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}", tg.create_time))
    ])
    error_message = "create_time should be an ISO 8601 timestamp, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.create_time])}"
  }

  # --- nested flattening: health_check_config object ---
  # The assertions below only inspect non-null objects of the list (a null
  # HealthCheckConfig returned by the API is a legitimate value and must not make
  # the whole expression fail).
  assert {
    condition = alltrue([
      for hc in [for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.health_check_config if tg.health_check_config != null] :
      hc.health_check_protocol == null || contains(["HTTP", "HTTPS", "TCP", "GRPC", "GRPCS"], hc.health_check_protocol)
    ])
    error_message = "health_check_config.health_check_protocol should be one of HTTP/HTTPS/TCP/GRPC/GRPCS when returned, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.health_check_config])}"
  }

  assert {
    condition = alltrue([
      for hc in [for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.health_check_config if tg.health_check_config != null] :
      hc.health_check_enabled == null || hc.health_check_enabled == true || hc.health_check_enabled == false
    ])
    error_message = "health_check_config.health_check_enabled should be a bool when returned, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.health_check_config])}"
  }

  assert {
    condition = alltrue([
      for hc in [for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.health_check_config if tg.health_check_config != null] :
      hc.health_check_port == null || (hc.health_check_port >= 0 && hc.health_check_port <= 65535)
    ])
    error_message = "health_check_config.health_check_port should be within 0~65535, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.health_check_config])}"
  }

  assert {
    condition = alltrue([
      for hc in [for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.health_check_config if tg.health_check_config != null] :
      hc.health_check_interval == null || (hc.health_check_interval >= 2 && hc.health_check_interval <= 300)
    ])
    error_message = "health_check_config.health_check_interval should be within 2~300 when returned, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.health_check_config])}"
  }

  # --- nested flattening: sticky_session_config object ---
  assert {
    condition = alltrue([
      for sc in [for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.sticky_session_config if tg.sticky_session_config != null] :
      sc.sticky_session_type == null || contains(["Insert", "Rewrite"], sc.sticky_session_type)
    ])
    error_message = "sticky_session_config.sticky_session_type should be Insert or Rewrite when returned, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.sticky_session_config])}"
  }

  assert {
    condition = alltrue([
      for sc in [for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.sticky_session_config if tg.sticky_session_config != null] :
      sc.cookie_timeout == null || (sc.cookie_timeout >= 1 && sc.cookie_timeout <= 86400)
    ])
    error_message = "sticky_session_config.cookie_timeout should be within 1~86400 when returned, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.sticky_session_config])}"
  }

  # --- nested flattening: tags is a list of tag_key/tag_value objects ---
  assert {
    condition = alltrue([
      for tg in [for t in data.tencentcloud_alb_target_groups.all.target_groups : t if t.tags != null] :
      length([for t in tg.tags : t.tag_key if t.tag_key != null]) == length(tg.tags)
    ])
    error_message = "every tags element should expose a non-null tag_key (list of {tag_key, tag_value}), got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg.tags])}"
  }
}

run "query_target_group_by_ids" {
  command = apply

  # target_group_ids is an exact-id lookup: the injected id must be the only
  # target group returned.
  assert {
    condition     = length(data.tencentcloud_alb_target_groups.by_ids.target_groups) == 1
    error_message = "querying with a single target_group_ids entry should return exactly one target group, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.by_ids.target_groups : tg.target_group_id])}"
  }

  assert {
    condition     = try(local.by_id_target_group.target_group_id, "") == var.target_group_id
    error_message = "the returned target_group_id should equal the queried id ${var.target_group_id}, got: ${jsonencode(data.tencentcloud_alb_target_groups.by_ids.target_groups)}"
  }

  # The by-id read and the paged list query must agree on the same cloud object.
  assert {
    condition = alltrue([
      for tg in data.tencentcloud_alb_target_groups.all.target_groups :
      tg.target_group_id != var.target_group_id || (
        tg.target_group_name == local.by_id_target_group_name &&
        tg.vpc_id == local.by_id_vpc_id &&
        tg.protocol == local.by_id_protocol &&
        tg.target_type == local.by_id_target_type
      )
    ])
    error_message = "the by-id read should report the same name/vpc/protocol/target_type as the list query for ${var.target_group_id}, got: ${jsonencode(local.by_id_target_group)} vs ${jsonencode([for tg in data.tencentcloud_alb_target_groups.all.target_groups : tg if tg.target_group_id == var.target_group_id])}"
  }

  # --- the query inputs are echoed back, the other one stays null ---
  assert {
    condition     = data.tencentcloud_alb_target_groups.by_ids.target_group_ids == tolist([var.target_group_id]) && data.tencentcloud_alb_target_groups.by_ids.filters == null
    error_message = "target_group_ids should echo the configured id and filters should stay null, got: ${jsonencode([data.tencentcloud_alb_target_groups.by_ids.target_group_ids, data.tencentcloud_alb_target_groups.by_ids.filters])}"
  }

  # Each read generates its own token, so the instances never share an id.
  assert {
    condition     = data.tencentcloud_alb_target_groups.by_ids.id != data.tencentcloud_alb_target_groups.all.id
    error_message = "each read generates a fresh random id, got the same one twice: ${data.tencentcloud_alb_target_groups.by_ids.id}"
  }
}

run "query_target_group_filtered_by_name" {
  command = apply

  # The TargetGroupName filter is applied server-side: the injected target group
  # must come back and every returned group must carry exactly that name.
  assert {
    condition     = contains([for tg in data.tencentcloud_alb_target_groups.filtered_by_name.target_groups : tg.target_group_id], var.target_group_id)
    error_message = "the TargetGroupName=${local.queried_target_group_name} filter should return the injected target group ${var.target_group_id}, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.filtered_by_name.target_groups : tg.target_group_id])}"
  }

  assert {
    condition = alltrue([
      for tg in data.tencentcloud_alb_target_groups.filtered_by_name.target_groups : tg.target_group_name == local.queried_target_group_name
    ])
    error_message = "every target group returned by the TargetGroupName filter should match ${local.queried_target_group_name}, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.filtered_by_name.target_groups : tg.target_group_name])}"
  }

  assert {
    condition = alltrue([
      for tg in data.tencentcloud_alb_target_groups.filtered_by_name.target_groups :
      contains([for b in data.tencentcloud_alb_target_groups.all.target_groups : b.target_group_id], tg.target_group_id)
    ])
    error_message = "the filtered target groups must be a subset of the unfiltered list, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.filtered_by_name.target_groups : tg.target_group_id])}"
  }

  assert {
    condition     = length(data.tencentcloud_alb_target_groups.filtered_by_name.filters) == 1 && data.tencentcloud_alb_target_groups.filtered_by_name.filters[0].name == "TargetGroupName" && data.tencentcloud_alb_target_groups.filtered_by_name.filters[0].values == tolist([local.queried_target_group_name]) && data.tencentcloud_alb_target_groups.filtered_by_name.target_group_ids == null
    error_message = "the configured filters block should keep name=TargetGroupName / values=[${local.queried_target_group_name}] and target_group_ids should stay null, got: ${jsonencode([data.tencentcloud_alb_target_groups.filtered_by_name.filters, data.tencentcloud_alb_target_groups.filtered_by_name.target_group_ids])}"
  }
}

run "query_target_group_filtered_by_vpc" {
  command = apply

  # VpcId filter: a server-side filter on the VPC read back for the target group.
  assert {
    condition     = contains([for tg in data.tencentcloud_alb_target_groups.filtered_by_vpc.target_groups : tg.target_group_id], var.target_group_id)
    error_message = "the VpcId=${local.queried_vpc_id} filter should return the injected target group ${var.target_group_id}, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.filtered_by_vpc.target_groups : tg.target_group_id])}"
  }

  assert {
    condition = alltrue([
      for tg in data.tencentcloud_alb_target_groups.filtered_by_vpc.target_groups : tg.vpc_id == local.queried_vpc_id
    ])
    error_message = "every target group returned by the VpcId filter should live in ${local.queried_vpc_id}, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.filtered_by_vpc.target_groups : tg.vpc_id])}"
  }

  assert {
    condition     = length(data.tencentcloud_alb_target_groups.filtered_by_vpc.filters) == 1 && data.tencentcloud_alb_target_groups.filtered_by_vpc.filters[0].name == "VpcId" && data.tencentcloud_alb_target_groups.filtered_by_vpc.filters[0].values == tolist([local.queried_vpc_id])
    error_message = "the configured filters block should keep name=VpcId / values=[${local.queried_vpc_id}], got: ${jsonencode(data.tencentcloud_alb_target_groups.filtered_by_vpc.filters)}"
  }
}

run "query_target_group_filtered_by_vpc_and_protocol" {
  command = apply

  # Two combined filters: a returned target group must satisfy both of them.
  assert {
    condition = alltrue([
      for tg in data.tencentcloud_alb_target_groups.filtered_by_vpc_and_protocol.target_groups :
      tg.vpc_id == local.queried_vpc_id && tg.protocol == var.filter_protocol
    ])
    error_message = "every target group returned by the combined VpcId/Protocol filter should match both, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.filtered_by_vpc_and_protocol.target_groups : "${tg.target_group_id}:${tg.vpc_id}:${tg.protocol}"])}"
  }

  assert {
    condition = alltrue([
      for tg in data.tencentcloud_alb_target_groups.filtered_by_vpc_and_protocol.target_groups :
      contains([for b in data.tencentcloud_alb_target_groups.filtered_by_vpc.target_groups : b.target_group_id], tg.target_group_id)
    ])
    error_message = "the combined filter result must be a subset of the VpcId-only result, got: ${jsonencode([for tg in data.tencentcloud_alb_target_groups.filtered_by_vpc_and_protocol.target_groups : tg.target_group_id])}"
  }

  assert {
    condition     = length(data.tencentcloud_alb_target_groups.filtered_by_vpc_and_protocol.filters) == 2 && data.tencentcloud_alb_target_groups.filtered_by_vpc_and_protocol.filters[0].name == "VpcId" && data.tencentcloud_alb_target_groups.filtered_by_vpc_and_protocol.filters[1].name == "Protocol" && data.tencentcloud_alb_target_groups.filtered_by_vpc_and_protocol.filters[1].values == tolist([var.filter_protocol])
    error_message = "the configured filters block should keep the two filters (VpcId then Protocol), got: ${jsonencode(data.tencentcloud_alb_target_groups.filtered_by_vpc_and_protocol.filters)}"
  }

  # Every read generates its own token, so the four instances never share an id.
  assert {
    condition     = data.tencentcloud_alb_target_groups.filtered_by_vpc_and_protocol.id != data.tencentcloud_alb_target_groups.filtered_by_vpc.id && data.tencentcloud_alb_target_groups.filtered_by_vpc.id != data.tencentcloud_alb_target_groups.filtered_by_name.id && data.tencentcloud_alb_target_groups.filtered_by_name.id != data.tencentcloud_alb_target_groups.all.id
    error_message = "every read generates its own random id, got a duplicate: ${jsonencode([data.tencentcloud_alb_target_groups.all.id, data.tencentcloud_alb_target_groups.filtered_by_name.id, data.tencentcloud_alb_target_groups.filtered_by_vpc.id, data.tencentcloud_alb_target_groups.filtered_by_vpc_and_protocol.id])}"
  }
}

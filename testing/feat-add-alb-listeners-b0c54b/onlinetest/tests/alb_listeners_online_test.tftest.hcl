# Online test for the tencentcloud_alb_listeners data source (DescribeListeners,
# ALB v2025-10-30).
#
# No override_data and no mock here: `terraform test` runs against the real
# cloud, so every assert below checks values returned by the DescribeListeners
# call of the executing account (and the read-back flattening done by the data
# source).
#
# The data source is read-only, so the configuration creates nothing and
# `terraform test` has nothing to destroy: no residue is left in the account and
# no pre-existing resource is modified.

run "query_all_listeners_of_load_balancer" {
  command = apply

  # --- state id: a random token generated at read time (fwHelper.BuildToken) ---
  assert {
    condition     = data.tencentcloud_alb_listeners.basic.id != "" && data.tencentcloud_alb_listeners.basic.id != null
    error_message = "the data source id should be the non-empty random token generated at read time, got: ${data.tencentcloud_alb_listeners.basic.id}"
  }

  assert {
    condition     = can(regex("^[A-Za-z0-9+/]{16,}={0,2}$", data.tencentcloud_alb_listeners.basic.id))
    error_message = "the id should be a base64 token (BuildToken), got: ${data.tencentcloud_alb_listeners.basic.id}"
  }

  # --- load_balancer_id echoes the configured (required) input ---
  assert {
    condition     = data.tencentcloud_alb_listeners.basic.load_balancer_id == var.load_balancer_id
    error_message = "load_balancer_id should echo the configured ALB instance, got: ${data.tencentcloud_alb_listeners.basic.load_balancer_id}"
  }

  # --- the omitted optional query inputs stay null in state ---
  assert {
    condition     = data.tencentcloud_alb_listeners.basic.listener_ids == null && data.tencentcloud_alb_listeners.basic.filters == null
    error_message = "listener_ids and filters were not configured and should stay null in state, got: ${jsonencode([data.tencentcloud_alb_listeners.basic.listener_ids, data.tencentcloud_alb_listeners.basic.filters])}"
  }

  # --- the listener list really comes from the cloud ---
  assert {
    condition     = length(data.tencentcloud_alb_listeners.basic.listeners) > 0
    error_message = "DescribeListeners should return at least one listener for ${var.load_balancer_id}; the case needs an ALB instance that already has a listener"
  }

  assert {
    condition     = alltrue([for l in data.tencentcloud_alb_listeners.basic.listeners : l.listener_id != null && can(regex("^lst-[0-9A-Za-z]{8}$", l.listener_id))])
    error_message = "every listener_id should be lst- followed by 8 alphanumeric characters, got: ${jsonencode([for l in data.tencentcloud_alb_listeners.basic.listeners : l.listener_id])}"
  }

  assert {
    condition     = alltrue([for l in data.tencentcloud_alb_listeners.basic.listeners : l.listener_port >= 1 && l.listener_port <= 65535])
    error_message = "every listener_port should be within 1~65535, got: ${jsonencode([for l in data.tencentcloud_alb_listeners.basic.listeners : l.listener_port])}"
  }

  assert {
    condition     = alltrue([for l in data.tencentcloud_alb_listeners.basic.listeners : contains(["HTTP", "HTTPS"], l.listener_protocol)])
    error_message = "every listener_protocol should be HTTP or HTTPS, got: ${jsonencode([for l in data.tencentcloud_alb_listeners.basic.listeners : l.listener_protocol])}"
  }

  # --- timestamps are ISO 8601 when present (CreateTime / ModifyTime) ---
  assert {
    condition = alltrue([
      for l in data.tencentcloud_alb_listeners.basic.listeners : l.create_time == null || can(regex("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}", l.create_time))
    ])
    error_message = "create_time should be an ISO 8601 timestamp, got: ${jsonencode([for l in data.tencentcloud_alb_listeners.basic.listeners : l.create_time])}"
  }

  assert {
    condition = alltrue([
      for l in data.tencentcloud_alb_listeners.basic.listeners : l.modify_time == null || can(regex("^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}", l.modify_time))
    ])
    error_message = "modify_time should be an ISO 8601 timestamp, got: ${jsonencode([for l in data.tencentcloud_alb_listeners.basic.listeners : l.modify_time])}"
  }

  # --- nested flattening: tags is a set of tag_key/tag_value objects ---
  assert {
    condition = alltrue([
      for l in data.tencentcloud_alb_listeners.basic.listeners :
      length([for t in l.tags : t.tag_key if t.tag_key != null]) == length(l.tags)
    ])
    error_message = "every tags element should expose a non-null tag_key (set of {tag_key, tag_value}), got: ${jsonencode([for l in data.tencentcloud_alb_listeners.basic.listeners : l.tags])}"
  }

  # --- nested flattening: x_forwarded_for_config is a (possibly null) object
  #     carrying the documented attributes once the API returns it ---
  assert {
    condition = alltrue([
      for l in data.tencentcloud_alb_listeners.basic.listeners :
      l.x_forwarded_for_config == null || l.x_forwarded_for_config.x_forwarded_for_mode == null || contains(["append", "remove", "passthrough"], l.x_forwarded_for_config.x_forwarded_for_mode)
    ])
    error_message = "x_forwarded_for_config.x_forwarded_for_mode should be append/remove/passthrough when returned, got: ${jsonencode([for l in data.tencentcloud_alb_listeners.basic.listeners : l.x_forwarded_for_config])}"
  }
}

run "query_listeners_filtered_by_protocol" {
  command = apply

  # The Protocol filter is applied server-side: only listeners of the configured
  # protocol come back, and never more than in the unfiltered read.
  assert {
    condition     = length(data.tencentcloud_alb_listeners.filtered_by_protocol.listeners) <= length(data.tencentcloud_alb_listeners.basic.listeners)
    error_message = "the filtered read must not return more listeners than the unfiltered read, got: ${length(data.tencentcloud_alb_listeners.filtered_by_protocol.listeners)} vs ${length(data.tencentcloud_alb_listeners.basic.listeners)}"
  }

  assert {
    condition     = alltrue([for l in data.tencentcloud_alb_listeners.filtered_by_protocol.listeners : l.listener_protocol == var.listener_protocol])
    error_message = "every listener returned by the Protocol=${var.listener_protocol} filter should match the protocol, got: ${jsonencode([for l in data.tencentcloud_alb_listeners.filtered_by_protocol.listeners : l.listener_protocol])}"
  }

  # Subset relation against the unfiltered result of the same ALB instance.
  assert {
    condition = alltrue([
      for l in data.tencentcloud_alb_listeners.filtered_by_protocol.listeners :
      contains([for b in data.tencentcloud_alb_listeners.basic.listeners : b.listener_id], l.listener_id)
    ])
    error_message = "the filtered listeners must be a subset of the unfiltered listeners of ${var.load_balancer_id}, got: ${jsonencode([for l in data.tencentcloud_alb_listeners.filtered_by_protocol.listeners : l.listener_id])}"
  }

  assert {
    condition     = data.tencentcloud_alb_listeners.filtered_by_protocol.listener_ids == null && length(data.tencentcloud_alb_listeners.filtered_by_protocol.filters) == 1 && data.tencentcloud_alb_listeners.filtered_by_protocol.filters[0].name == "Protocol" && data.tencentcloud_alb_listeners.filtered_by_protocol.filters[0].values == tolist([var.listener_protocol])
    error_message = "the configured filters block should keep name=Protocol / values=[${var.listener_protocol}], got: ${jsonencode(data.tencentcloud_alb_listeners.filtered_by_protocol.filters)}"
  }

  # Each read generates its own token, so the two instances never share an id.
  assert {
    condition     = data.tencentcloud_alb_listeners.filtered_by_protocol.id != data.tencentcloud_alb_listeners.basic.id
    error_message = "each read generates a fresh random id, got the same one twice: ${data.tencentcloud_alb_listeners.filtered_by_protocol.id}"
  }
}

run "query_listener_by_listener_ids" {
  command = apply

  # listener_ids is an exact-id lookup: the queried id (taken from the real cloud
  # response of the unfiltered read) must be the only listener returned.
  assert {
    condition     = length(data.tencentcloud_alb_listeners.by_listener_id.listeners) == 1
    error_message = "querying by a single listener_ids entry should return exactly one listener, got: ${jsonencode([for l in data.tencentcloud_alb_listeners.by_listener_id.listeners : l.listener_id])}"
  }

  assert {
    condition     = data.tencentcloud_alb_listeners.by_listener_id.listeners[0].listener_id == data.tencentcloud_alb_listeners.basic.listeners[0].listener_id
    error_message = "the returned listener_id should equal the queried id ${data.tencentcloud_alb_listeners.basic.listeners[0].listener_id}, got: ${data.tencentcloud_alb_listeners.by_listener_id.listeners[0].listener_id}"
  }

  assert {
    condition     = data.tencentcloud_alb_listeners.by_listener_id.listeners[0].listener_port == data.tencentcloud_alb_listeners.basic.listeners[0].listener_port && data.tencentcloud_alb_listeners.by_listener_id.listeners[0].listener_protocol == data.tencentcloud_alb_listeners.basic.listeners[0].listener_protocol
    error_message = "the single-id read should report the same port/protocol as the unfiltered read for that listener"
  }

  assert {
    condition     = data.tencentcloud_alb_listeners.by_listener_id.listener_ids == tolist([data.tencentcloud_alb_listeners.basic.listeners[0].listener_id]) && data.tencentcloud_alb_listeners.by_listener_id.filters == null
    error_message = "listener_ids should echo the configured query input and filters should stay null, got: ${jsonencode([data.tencentcloud_alb_listeners.by_listener_id.listener_ids, data.tencentcloud_alb_listeners.by_listener_id.filters])}"
  }

  assert {
    condition     = data.tencentcloud_alb_listeners.by_listener_id.id != data.tencentcloud_alb_listeners.basic.id && data.tencentcloud_alb_listeners.by_listener_id.id != data.tencentcloud_alb_listeners.filtered_by_protocol.id
    error_message = "every read generates its own random id, got a duplicate: ${data.tencentcloud_alb_listeners.by_listener_id.id}"
  }
}

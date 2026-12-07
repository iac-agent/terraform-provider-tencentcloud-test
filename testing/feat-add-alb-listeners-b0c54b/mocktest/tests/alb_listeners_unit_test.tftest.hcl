# Mock tests for the tencentcloud_alb_listeners data source (DescribeListeners,
# ALB v2025-10-30).
#
# override_data replaces the values the data source read stores, so no cloud
# API request is made. Terraform's override_data cannot build a list-of-object
# value for a framework ListNestedAttribute (it always yields a tuple and fails
# with `expected object type, found tuple`; function calls such as tolist() are
# rejected in override values as well), so the computed `listeners` list is not
# mocked and stays an empty list. The query-input mapping (required
# load_balancer_id, optional listener_ids / filters) and the id are asserted
# directly here; the listeners element flattening (incl. tags and
# x_forwarded_for_config) is covered by the provider Go unit tests in
# data_source_tc_alb_listeners_test.go.

override_data {
  target = data.tencentcloud_alb_listeners.filtered
  values = {
    id               = "mock-alb-listeners-filtered"
    load_balancer_id = "alb-f8q2xk9m"
    listener_ids     = ["lst-d9p3k7wa"]
    filters = [
      {
        name   = "Protocol"
        values = ["HTTP"]
      }
    ]
  }
}

override_data {
  target = data.tencentcloud_alb_listeners.minimal
  values = {
    id               = "mock-alb-listeners-minimal"
    load_balancer_id = "alb-e5f6g7h8"
  }
}

run "query_listeners_with_filters" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_listeners.filtered.id == "mock-alb-listeners-filtered"
    error_message = "the data source id should resolve to the mocked token generated at read time"
  }

  assert {
    condition     = data.tencentcloud_alb_listeners.filtered.load_balancer_id == "alb-f8q2xk9m" && data.tencentcloud_alb_listeners.filtered.listener_ids == tolist(["lst-d9p3k7wa"])
    error_message = "the required load_balancer_id and the optional listener_ids should keep the configured query inputs"
  }

  assert {
    condition     = length(data.tencentcloud_alb_listeners.filtered.filters) == 1 && data.tencentcloud_alb_listeners.filtered.filters[0].name == "Protocol" && data.tencentcloud_alb_listeners.filtered.filters[0].values == tolist(["HTTP"])
    error_message = "the configured filters block should keep name=Protocol / values=[HTTP]"
  }

  assert {
    condition     = length(data.tencentcloud_alb_listeners.filtered.listeners) == 0
    error_message = "the unmocked computed listeners list should be an empty list in mock state"
  }
}

run "query_listeners_required_only" {
  command = apply

  assert {
    condition     = data.tencentcloud_alb_listeners.minimal.id == "mock-alb-listeners-minimal"
    error_message = "the data source id should resolve to its own mocked token"
  }

  assert {
    condition     = data.tencentcloud_alb_listeners.minimal.load_balancer_id == "alb-e5f6g7h8"
    error_message = "load_balancer_id is the only required argument and should keep the configured value"
  }

  assert {
    condition     = data.tencentcloud_alb_listeners.minimal.listener_ids == null && data.tencentcloud_alb_listeners.minimal.filters == null
    error_message = "omitted optional query inputs should stay null in state"
  }

  assert {
    condition     = length(data.tencentcloud_alb_listeners.minimal.listeners) == 0 && data.tencentcloud_alb_listeners.minimal.id != data.tencentcloud_alb_listeners.filtered.id
    error_message = "the unmocked listeners list should be empty and the two instances should carry distinct ids"
  }
}

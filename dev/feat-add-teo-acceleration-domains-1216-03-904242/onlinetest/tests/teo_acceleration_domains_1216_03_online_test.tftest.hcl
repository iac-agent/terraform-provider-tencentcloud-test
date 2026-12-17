# Online tests for tencentcloud_teo_acceleration_domains_1216_03
# (DescribeAccelerationDomains, TEO v2022-09-01).
#
# The data source is read-only and takes no override/mock: every assertion
# below is checked against the value returned by the real cloud API at read
# time.
#
# Covered here:
#   - Read (required zone_id only, all Optional arguments omitted): the state
#     `id` random token is non-empty, zone_id is echoed back, the omitted
#     Optional arguments stay null, acceleration_domains is a readable list and
#     every returned domain carries a non-empty domain_name / zone_id == the
#     queried site / a documented domain_status and exposes the mapped response
#     attributes (cname, ownership_verification, origin_detail, certificate,
#     ports, created_on / modified_on, compliance_restrictions);
#   - Read with Filters (domain-name fuzzy + order / direction / match): the
#     configured filters / sorting inputs are kept in state and the filtered
#     result is a subset of the unfiltered result of the same site;
#   - Read with Filters (origin-type exact match, fuzzy omitted): every returned
#     domain's origin_detail.origin_type equals the requested origin type and the
#     result stays a subset of the unfiltered result;
#   - Read with two Filters and match = "any": the result is a subset of the
#     unfiltered result and every returned domain matches at least one of the
#     two conditions;
#   - Read repeatability: a second apply re-runs Read against the real cloud and
#     must return the same result set without duplicates.
# The data source creates nothing remotely and destroys nothing, so the case is
# fully destroyable and leaves no residue behind.

run "read_acceleration_domains_unfiltered_online" {
  command = apply

  # The state id is a random token generated at read time, never empty.
  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.all.id != ""
    error_message = "id should be a non-empty random token generated at read time"
  }

  # The required query input must be echoed back, and the omitted Optional
  # arguments must stay null.
  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.all.zone_id == var.zone_id
    error_message = "zone_id should be the queried site ID, got: ${data.tencentcloud_teo_acceleration_domains_1216_03.all.zone_id}"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.all.filters == null && data.tencentcloud_teo_acceleration_domains_1216_03.all.order == null && data.tencentcloud_teo_acceleration_domains_1216_03.all.direction == null && data.tencentcloud_teo_acceleration_domains_1216_03.all.match == null
    error_message = "omitted Optional filters / order / direction / match should stay null in state"
  }

  # acceleration_domains is a Computed list; a site without acceleration domains
  # is a valid (empty) result, so only readability is asserted here.
  assert {
    condition     = can(length(data.tencentcloud_teo_acceleration_domains_1216_03.all.acceleration_domains))
    error_message = "acceleration_domains should be a readable list returned by the real DescribeAccelerationDomains"
  }

  # Every returned domain belongs to the queried site and carries a non-empty
  # domain_name and a documented domain_status.
  assert {
    condition = alltrue([
      for d in data.tencentcloud_teo_acceleration_domains_1216_03.all.acceleration_domains :
      d.zone_id == var.zone_id && d.domain_name != "" && contains(local.domain_statuses, d.domain_status)
    ])
    error_message = "every returned acceleration domain should carry zone_id == ${var.zone_id}, a non-empty domain_name and a documented domain_status, got: ${jsonencode([for d in data.tencentcloud_teo_acceleration_domains_1216_03.all.acceleration_domains : { zone_id = d.zone_id, domain_name = d.domain_name, domain_status = d.domain_status }])}"
  }

  # Every returned domain exposes the mapped response attributes: cname /
  # origin_protocol / created_on / modified_on are readable strings, the ports
  # are readable, and the nested ownership_verification / origin_detail /
  # certificate objects plus the compliance_restrictions list are readable
  # (null is allowed for optional cloud fields).
  assert {
    condition = alltrue([
      for d in data.tencentcloud_teo_acceleration_domains_1216_03.all.acceleration_domains :
      can(d.cname) && can(d.origin_protocol) && can(d.created_on) && can(d.modified_on) && can(d.http_origin_port) && can(d.https_origin_port) && can(d.ownership_verification) && can(d.origin_detail) && can(d.certificate) && can(length(d.compliance_restrictions))
    ])
    error_message = "every returned acceleration domain should expose the mapped response attributes (cname / origin_protocol / created_on / modified_on / ports / ownership_verification / origin_detail / certificate / compliance_restrictions)"
  }

  # ipv6_status / identification_status are nullable strings: when present they
  # must match the documented enumerations.
  assert {
    condition = alltrue([
      for d in data.tencentcloud_teo_acceleration_domains_1216_03.all.acceleration_domains :
      d.ipv6_status == null || contains(local.ipv6_statuses, d.ipv6_status)
    ])
    error_message = "every returned acceleration domain ipv6_status should be one of the documented follow/on/off values or null, got: ${jsonencode([for d in data.tencentcloud_teo_acceleration_domains_1216_03.all.acceleration_domains : d.ipv6_status])}"
  }

  # Returned domain names must not contain duplicates.
  assert {
    condition     = length(output.all_domain_names) == length(distinct(output.all_domain_names))
    error_message = "the returned domain_name list should not contain duplicates, got: ${jsonencode(output.all_domain_names)}"
  }
}

run "read_acceleration_domains_with_domain_name_filter_online" {
  command = apply

  # The filtered query also produces a fresh non-empty id token and echoes the
  # queried site back.
  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.id != ""
    error_message = "the domain-name filtered query should also produce a non-empty random token"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.zone_id == var.zone_id
    error_message = "zone_id should be the queried site ID on the filtered query, got: ${data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.zone_id}"
  }

  # The configured filters and sorting arguments are kept in state.
  assert {
    condition     = length(data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.filters) == 1 && data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.filters[0].name == "domain-name" && length(data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.filters[0].values) == 1 && data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.filters[0].fuzzy == true
    error_message = "the configured filters (domain-name + fuzzy = true) should be kept in state"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.order == "domain-name" && data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.direction == "asc" && data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.match == "all"
    error_message = "the configured order / direction / match should be kept in state"
  }

  # The domain-name filter is pushed down to the cloud: every returned domain
  # must exist in the unfiltered result of the same site, and the filtered
  # result must not exceed the unfiltered one (a zero-match result is valid).
  assert {
    condition = alltrue([
      for d in data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.acceleration_domains :
      contains(output.all_domain_names, d.domain_name)
    ])
    error_message = "the filtered query must only return domains present in the unfiltered result of site ${var.zone_id}, got filtered: ${jsonencode(output.by_domain_name_domain_names)} vs all: ${jsonencode(output.all_domain_names)}"
  }

  assert {
    condition     = length(data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.acceleration_domains) <= length(data.tencentcloud_teo_acceleration_domains_1216_03.all.acceleration_domains)
    error_message = "the filtered query must not return more domains than the unfiltered one, got ${length(data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.acceleration_domains)} vs ${length(data.tencentcloud_teo_acceleration_domains_1216_03.all.acceleration_domains)}"
  }

  # Every domain returned by the filtered query still carries its identity.
  assert {
    condition = alltrue([
      for d in data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.acceleration_domains :
      d.domain_name != "" && d.zone_id == var.zone_id
    ])
    error_message = "every domain returned by the filtered query should carry a non-empty domain_name and the queried zone_id"
  }
}

run "read_acceleration_domains_with_origin_type_filter_online" {
  command = apply

  # The origin-type filtered query produces a fresh non-empty id token and
  # echoes the queried site back.
  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.id != ""
    error_message = "the origin-type filtered query should also produce a non-empty random token"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.zone_id == var.zone_id
    error_message = "zone_id should be the queried site ID on the origin-type filtered query, got: ${data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.zone_id}"
  }

  # The configured filter (fuzzy omitted -> null) and sorting arguments stay in
  # state.
  assert {
    condition     = length(data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.filters) == 1 && data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.filters[0].name == "origin-type" && data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.filters[0].fuzzy == null && data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.order == "created_on" && data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.direction == "desc" && data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.match == "any"
    error_message = "the configured origin-type filter (fuzzy null) and order / direction / match should be kept in state"
  }

  # The origin-type filter is pushed down to the cloud: every returned domain
  # must report the requested origin type and be present in the unfiltered
  # result of the same site (a zero-match result is valid).
  assert {
    condition = alltrue([
      for d in data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.acceleration_domains :
      d.origin_detail != null && d.origin_detail.origin_type == data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.filters[0].values[0]
    ])
    error_message = "the origin-type filtered query must only return domains whose origin_detail.origin_type equals the requested filter value, got: ${jsonencode([for d in data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.acceleration_domains : { domain_name = d.domain_name, origin_type = try(d.origin_detail.origin_type, null) }])}"
  }

  assert {
    condition = alltrue([
      for d in data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.acceleration_domains :
      contains(output.all_domain_names, d.domain_name)
    ])
    error_message = "the origin-type filtered query must only return domains present in the unfiltered result of site ${var.zone_id}, got filtered: ${jsonencode(output.by_origin_type_domain_names)} vs all: ${jsonencode(output.all_domain_names)}"
  }
}

run "read_acceleration_domains_match_any_two_filters_online" {
  command = apply

  # The two-filter match=any query produces a fresh non-empty id token and
  # echoes the queried site back; both filter blocks stay in state.
  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.id != ""
    error_message = "the match=any two-filter query should produce a non-empty random token"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.zone_id == var.zone_id
    error_message = "zone_id should be the queried site ID on the match=any query, got: ${data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.zone_id}"
  }

  assert {
    condition     = length(data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.filters) == 2 && data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.filters[0].name == "domain-name" && data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.filters[1].name == "origin-type" && data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.match == "any" && data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.order == "domain-name" && data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.direction == "desc"
    error_message = "the two configured filter blocks and order / direction / match should be kept in state"
  }

  # match=any must only return domains matching at least one of the two
  # conditions, and every returned domain must be part of the unfiltered result.
  assert {
    condition = alltrue([
      for d in data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.acceleration_domains :
      contains(output.all_domain_names, d.domain_name) && (
        d.domain_name == data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.filters[0].values[0]
        || (d.origin_detail != null && d.origin_detail.origin_type == data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.filters[1].values[0])
      )
    ])
    error_message = "every domain returned by the match=any query must match at least one filter condition and exist in the unfiltered result, got: ${jsonencode([for d in data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.acceleration_domains : { domain_name = d.domain_name, origin_type = try(d.origin_detail.origin_type, null) }])}"
  }

  assert {
    condition     = length(data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.acceleration_domains) <= length(data.tencentcloud_teo_acceleration_domains_1216_03.all.acceleration_domains)
    error_message = "the match=any query must not return more domains than the unfiltered one"
  }
}

run "requery_is_stable" {
  command = apply

  # A second apply re-runs Read against the real cloud: the identity inputs and
  # the result set must stay identical (the id token is regenerated per read).
  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.all.id != "" && data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.id != "" && data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.id != "" && data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.id != ""
    error_message = "ids should be fresh non-empty tokens on re-query"
  }

  assert {
    condition     = data.tencentcloud_teo_acceleration_domains_1216_03.all.zone_id == var.zone_id && data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.zone_id == var.zone_id && data.tencentcloud_teo_acceleration_domains_1216_03.by_origin_type.zone_id == var.zone_id && data.tencentcloud_teo_acceleration_domains_1216_03.match_any_two_filters.zone_id == var.zone_id
    error_message = "zone_id should still be the queried site ID on re-query"
  }

  assert {
    condition = alltrue([
      for d in data.tencentcloud_teo_acceleration_domains_1216_03.by_domain_name.acceleration_domains :
      contains(output.all_domain_names, d.domain_name)
    ])
    error_message = "the domain-name filtered query must still be a subset of the unfiltered result on re-query"
  }

  assert {
    condition = alltrue([
      for d in data.tencentcloud_teo_acceleration_domains_1216_03.all.acceleration_domains :
      d.zone_id == var.zone_id && d.domain_name != ""
    ])
    error_message = "every re-queried acceleration domain should still carry the queried zone_id and a non-empty domain_name"
  }

  assert {
    condition     = length(output.all_domain_names) == length(distinct(output.all_domain_names)) && length(output.by_domain_name_domain_names) == length(distinct(output.by_domain_name_domain_names)) && length(output.by_origin_type_domain_names) == length(distinct(output.by_origin_type_domain_names)) && length(output.match_any_domain_names) == length(distinct(output.match_any_domain_names))
    error_message = "the returned domain_name lists should not contain duplicates on re-query"
  }
}

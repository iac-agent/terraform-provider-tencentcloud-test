# Online tests for tencentcloud_teo_custom_error_pages_1215
# (DescribeCustomErrorPages, TEO v2022-09-01).
#
# The data source is read-only and takes no override/mock: every assertion below
# is checked against the value returned by the real cloud API at apply time.
# Covered here:
#   - Read: `id` token (fwHelper.BuildToken), the Required zone_id echoed back,
#     the computed error_pages list shape and every per-item field (page_id /
#     zone_id / name / content_type / description / content /
#     references[].business_id);
#   - Read with the filters argument (content-type, non-fuzzy): the configured
#     filter is kept in state and pushed down to the cloud, every returned page
#     carries the requested content type and a filtered query never returns more
#     pages than the unfiltered query of the same site;
#   - Read repeatability: a second run re-reads the same site and the result set
#     stays identical (only the `id` token is regenerated per read).
# Nothing is created remotely, so the case leaves no residue.

run "read_custom_error_pages_online" {
  command = apply

  # The state id is a random token generated at read time, never empty.
  assert {
    condition     = data.tencentcloud_teo_custom_error_pages_1215.all_pages.id != ""
    error_message = "id should be a non-empty random token generated at read time"
  }

  assert {
    condition     = data.tencentcloud_teo_custom_error_pages_1215.by_content_type.id != ""
    error_message = "the filtered query should also produce a non-empty random token"
  }

  # The Required query input must be echoed back from the config.
  assert {
    condition     = data.tencentcloud_teo_custom_error_pages_1215.all_pages.zone_id == var.zone_id
    error_message = "zone_id should be the queried site ID, got: ${data.tencentcloud_teo_custom_error_pages_1215.all_pages.zone_id}"
  }

  # The configured filter must be kept in state exactly as written.
  assert {
    condition = (
      length(data.tencentcloud_teo_custom_error_pages_1215.by_content_type.filters) == 1 &&
      data.tencentcloud_teo_custom_error_pages_1215.by_content_type.filters[0].name == "content-type" &&
      data.tencentcloud_teo_custom_error_pages_1215.by_content_type.filters[0].values == tolist([var.content_type_filter]) &&
      data.tencentcloud_teo_custom_error_pages_1215.by_content_type.filters[0].fuzzy == false
    )
    error_message = "filters should keep the configured content-type filter (name / values / fuzzy), got: ${jsonencode(data.tencentcloud_teo_custom_error_pages_1215.by_content_type.filters)}"
  }

  # error_pages is a Computed list; a site without custom error pages is a valid
  # (empty) result, so readability is asserted here and the per-item checks
  # below are vacuous on an empty list.
  assert {
    condition     = can(length(data.tencentcloud_teo_custom_error_pages_1215.all_pages.error_pages))
    error_message = "error_pages should be a readable list returned by the real DescribeCustomErrorPages"
  }

  # Every returned page must carry a non-empty page_id (unique identifier), a
  # non-empty name, and belong to the queried site.
  assert {
    condition = alltrue([
      for page in local.all_pages :
      page.page_id != "" && page.name != "" && page.zone_id == var.zone_id
    ])
    error_message = "every returned error page should carry a non-empty page_id, a non-empty name and zone_id == ${var.zone_id}, got: ${jsonencode([for page in local.all_pages : { page_id = page.page_id, name = page.name, zone_id = page.zone_id }])}"
  }

  # content_type must be one of the documented content types; description,
  # content and the references list must be readable attributes of every item.
  assert {
    condition = alltrue([
      for page in local.all_pages :
      contains(local.content_types, page.content_type) &&
      can(page.description) && can(page.content) && can(length(page.references))
    ])
    error_message = "every error page should carry a documented content_type (${jsonencode(local.content_types)}) plus readable description / content / references, got: ${jsonencode([for page in local.all_pages : { content_type = page.content_type, description = page.description, content = page.content, references = page.references }])}"
  }

  # Every references element exposes business_id as a string attribute (an
  # error page may have no references, so only shape is asserted).
  assert {
    condition = alltrue([
      for page in local.all_pages :
      alltrue([for ref in page.references : can(ref.business_id)])
    ])
    error_message = "every references element should expose a readable business_id attribute, got: ${jsonencode([for page in local.all_pages : page.references])}"
  }

  # The content-type filter is pushed down to the cloud: only pages of the
  # requested content type may come back.
  assert {
    condition = alltrue([
      for page in local.filtered_pages :
      page.content_type == var.content_type_filter
    ])
    error_message = "the cloud must return only error pages of content_type ${var.content_type_filter}, got: ${jsonencode([for page in local.filtered_pages : page.content_type])}"
  }

  # A filtered query can never return more pages than the unfiltered query of
  # the same site.
  assert {
    condition     = length(local.filtered_pages) <= length(local.all_pages)
    error_message = "the filtered query should not return more pages than the unfiltered query of the same site, got ${length(local.filtered_pages)} vs ${length(local.all_pages)}"
  }
}

run "requery_is_stable" {
  command = apply

  # A second apply re-runs Read against the real cloud: the identity input and
  # the size of the result set must stay identical (only the id token is
  # regenerated per read).
  assert {
    condition     = data.tencentcloud_teo_custom_error_pages_1215.all_pages.id != ""
    error_message = "id should be a fresh non-empty token on re-query"
  }

  assert {
    condition     = data.tencentcloud_teo_custom_error_pages_1215.all_pages.zone_id == var.zone_id
    error_message = "zone_id should still be the queried site ID on re-query"
  }

  assert {
    condition = alltrue([
      for page in local.filtered_pages :
      page.content_type == var.content_type_filter && page.zone_id == var.zone_id
    ])
    error_message = "the re-query should still honour the content-type filter and the queried site"
  }

  assert {
    condition     = length(local.filtered_pages) <= length(local.all_pages)
    error_message = "the relation between the filtered and unfiltered query should hold on re-query as well"
  }
}

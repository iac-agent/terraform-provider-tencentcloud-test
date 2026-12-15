provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for tencentcloud_teo_custom_error_pages_1215 (teo v2022-09-01,
# framework stack, data source only: the single Read calls
# DescribeCustomErrorPages with ZoneId / Filters and maps the returned
# ErrorPages list into state; the provider pages internally with Offset / Limit
# and `id` is a random token generated at read time).
#
# The data source is read-only, so nothing is created remotely: it only queries
# the custom error pages of an existing EdgeOne site (zone_id) owned by the
# execution credentials. The site and its error pages are never modified,
# deletion protection is not involved and `terraform test` has nothing to
# destroy, so the case leaves no residue behind.
# ==============================================================================

# Unfiltered query: only the Required zone_id is set, i.e. "return every custom
# error page of this site".
data "tencentcloud_teo_custom_error_pages_1215" "all_pages" {
  zone_id = var.zone_id
}

# Filtered query: content-type filter (non-fuzzy) drives the nested
# filters list(object{name, values, fuzzy}) argument.
data "tencentcloud_teo_custom_error_pages_1215" "by_content_type" {
  zone_id = var.zone_id

  filters = [
    {
      name   = "content-type"
      values = [var.content_type_filter]
      fuzzy  = false
    }
  ]
}

locals {
  # Documented content types of a custom error page.
  content_types = ["text/html", "application/json", "text/plain", "text/xml"]

  filtered_pages = data.tencentcloud_teo_custom_error_pages_1215.by_content_type.error_pages
  all_pages      = data.tencentcloud_teo_custom_error_pages_1215.all_pages.error_pages
}

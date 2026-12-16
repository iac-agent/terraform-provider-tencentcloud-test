provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Online test for tencentcloud_teo_identifications_1215 (teo v2022-09-01,
# framework stack, data source only: the single Read calls DescribeIdentifications
# with the Required filters list(object{name, values}) - here name = "zone-name",
# values = [var.zone_name] - and the provider pages Offset / Limit internally,
# then maps the returned Identifications list into state. `id` is a random token
# generated at read time (JSON resource_id = fwHelper.BuildToken()).
#
# The data source is read-only, so nothing is created remotely: it only queries
# the site verification information of an EdgeOne site owned by the execution
# credentials. The site is never modified or deleted, deletion protection is not
# involved and `terraform test` has nothing to destroy, so the case can never
# leave residue behind and references no pre-existing cloud object by ID.
# ==============================================================================

data "tencentcloud_teo_identifications_1215" "filtered" {
  filters = [
    {
      name   = "zone-name"
      values = [var.zone_name]
    },
  ]
}

locals {
  identifications = data.tencentcloud_teo_identifications_1215.filtered.identifications
}

output "identifications_count" {
  value = length(local.identifications)
}

output "identification_zone_names" {
  value = [for i in local.identifications : i.zone_name]
}

output "identification_signatures" {
  value = [for i in local.identifications : "${i.zone_name}|${i.domain}|${i.status}"]
}

output "datasource_id" {
  value = data.tencentcloud_teo_identifications_1215.filtered.id
}

provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_teo_identifications_1215 is the read-only data source wrapping
# DescribeIdentifications (TEO v2022-09-01). The only configurable argument is
# filters (Required list of {name, values});
# name = "zone-name" filters by site name.
data "tencentcloud_teo_identifications_1215" "example" {
  filters = [
    {
      name   = "zone-name"
      values = [var.zone_name]
    },
  ]
}

output "filter_name" {
  value = data.tencentcloud_teo_identifications_1215.example.filters[0].name
}

output "filter_values" {
  value = data.tencentcloud_teo_identifications_1215.example.filters[0].values
}

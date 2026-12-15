# Negative case: filters[].values is Required by the authoritative schema.
data "tencentcloud_teo_origin_group_1215" "neg" {
  zone_id = "zone-mock1215-neg"
  filters = [
    {
      name = "origin-group-id"
    }
  ]
}

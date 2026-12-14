provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

data "tencentcloud_teo_custom_error_pages_1214" "example" {
  zone_id = "zone-mock1214"

  filters = [
    {
      name   = "name"
      values = ["mock-error-page"]
      fuzzy  = true
    }
  ]
}

# Minimal configuration: optional filters omitted.
data "tencentcloud_teo_custom_error_pages_1214" "minimal" {
  zone_id = "zone-mock1214-min"
}

output "error_page_count" {
  value = length(data.tencentcloud_teo_custom_error_pages_1214.example.error_pages)
}

output "example_zone_id" {
  value = data.tencentcloud_teo_custom_error_pages_1214.example.zone_id
}

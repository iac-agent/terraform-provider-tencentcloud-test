provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

resource "tencentcloud_teo_function_1203" "example" {
  zone_id = "zone-mock1203"
  name    = var.function_name
  content = var.function_content
  remark  = var.function_remark
}

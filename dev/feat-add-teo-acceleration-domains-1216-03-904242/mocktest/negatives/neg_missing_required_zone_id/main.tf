provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing required zone_id.
data "tencentcloud_teo_acceleration_domains_1216_03" "neg" {
  order = "domain-name"
}

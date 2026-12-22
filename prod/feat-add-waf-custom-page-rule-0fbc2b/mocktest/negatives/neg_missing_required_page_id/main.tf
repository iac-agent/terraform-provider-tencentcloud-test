provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative case: Required argument page_id omitted from the data source config.
data "tencentcloud_waf_custom_page_rule" "neg" {
}

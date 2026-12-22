provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative case: Required nested argument filters[].name omitted.
data "tencentcloud_waf_custom_page_rule" "neg" {
  page_id = "1765432101"

  filters = [
    {
      values      = ["mock.example.com"]
      exact_match = true
    },
  ]
}

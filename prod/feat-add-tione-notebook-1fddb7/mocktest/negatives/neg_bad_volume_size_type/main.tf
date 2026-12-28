# Negative type case: `volume_size_in_gb` is a number (int64) attribute
# in the authoritative data; a non-convertible string must be rejected at
# plan. `terraform validate` must fail with "Invalid value for input
# variable / Unsuitable value type" style error, not be accepted.
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

resource "tencentcloud_tione_notebook" "neg" {
  name                   = "tf-mock-neg"
  charge_type            = "POSTPAID_BY_HOUR"
  log_enable             = false
  root_access            = false
  auto_stopping          = false
  direct_internet_access = false
  volume_size_in_gb      = "abc"

  resource_conf = {
    instance_type = "TI.S.LARGE.POST"
  }
}

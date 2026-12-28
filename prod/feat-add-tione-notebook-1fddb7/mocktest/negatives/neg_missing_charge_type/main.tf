# Negative schema case: the Required argument `charge_type` is
# intentionally omitted. `terraform validate` must fail with
# "Missing required argument".
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

resource "tencentcloud_tione_notebook" "neg" {
  name                   = "tf-mock-neg"
  log_enable             = false
  root_access            = false
  auto_stopping          = false
  direct_internet_access = false

  resource_conf = {
    instance_type = "TI.S.LARGE.POST"
  }
}

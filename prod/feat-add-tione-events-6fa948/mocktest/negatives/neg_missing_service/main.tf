# Negative schema case: the Required argument `service` is intentionally
# omitted. `terraform validate` must fail with "Missing required argument".
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

data "tencentcloud_tione_events" "neg" {
  service_id = "nb-mock-pod-12345"
}

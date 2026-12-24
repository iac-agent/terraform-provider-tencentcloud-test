provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

resource "tencentcloud_alb_listener_additional_certificate_attachment" "missing_listener_id" {
  load_balancer_id = "alb-mock0001"
  certificate_id   = "cert-mock0001"
}

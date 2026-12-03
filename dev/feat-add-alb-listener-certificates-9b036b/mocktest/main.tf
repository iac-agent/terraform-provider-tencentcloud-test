provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_alb_listener_certificates is the read-only data source for
# DescribeListenerCertificates (ALB v2025-10-30): it returns the certificates
# bound to an existing listener identified by load_balancer_id + listener_id.
data "tencentcloud_alb_listener_certificates" "svr" {
  certificate_type = "SVR"
  listener_id      = "lst-d9p3k7wa"
  load_balancer_id = "alb-f8q2xk9m"
}

# Second instance with a different certificate type, to cover the query-input
# mapping independently of the first instance.
data "tencentcloud_alb_listener_certificates" "ca" {
  certificate_type = "CA"
  listener_id      = "lst-a1b2c3d4"
  load_balancer_id = "alb-e5f6g7h8"
}

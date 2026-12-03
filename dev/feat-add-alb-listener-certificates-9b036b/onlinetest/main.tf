provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_alb_listener_certificates is a read-only data source for
# DescribeListenerCertificates (ALB v2025-10-30). Both instances below query
# the same listener supplied at execution time and only READ cloud state: they
# never create, modify or delete anything, so terraform test teardown leaves
# no residue.
data "tencentcloud_alb_listener_certificates" "svr" {
  certificate_type = "SVR"
  listener_id      = var.listener_id
  load_balancer_id = var.load_balancer_id
}

# A second instance queries the CA certificate type for the same listener.
# It verifies that CertificateType is really forwarded to the cloud API
# (a CA query is independent of the SVR query above).
data "tencentcloud_alb_listener_certificates" "ca" {
  certificate_type = "CA"
  listener_id      = var.listener_id
  load_balancer_id = var.load_balancer_id
}

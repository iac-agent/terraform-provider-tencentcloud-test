provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource blocks for tencentcloud_alb_listener_additional_certificate_attachment
# (AssociateListenerAdditionalCertificates / DescribeListenerCertificates /
#  DisassociateListenerAdditionalCertificates, alb v20251030).
#
# Schema per the authoritative resource data:
#   load_balancer_id  string  Required (alb-xxxxxxxx), RequiresReplace
#   listener_id       string  Required (lst-xxxxxxxx), RequiresReplace
#   certificate_id    string  Required, RequiresReplace
#   id                string  Computed (<load_balancer_id>#<listener_id>#<certificate_id>)
#   timeouts          block   Optional (create / delete)
# Mock tests never reach the real cloud API.
# ==============================================================================

# Minimal configuration: only the three Required identifiers.
resource "tencentcloud_alb_listener_additional_certificate_attachment" "minimal" {
  load_balancer_id = "alb-mock0001"
  listener_id      = "lst-mock0001"
  certificate_id   = "cert-mock0001"
}

# Full configuration: Required attributes plus the Optional timeouts block.
resource "tencentcloud_alb_listener_additional_certificate_attachment" "full" {
  load_balancer_id = "alb-mock0002"
  listener_id      = "lst-mock0002"
  certificate_id   = "cert-mock0002"

  timeouts {
    create = "20m"
    delete = "20m"
  }
}

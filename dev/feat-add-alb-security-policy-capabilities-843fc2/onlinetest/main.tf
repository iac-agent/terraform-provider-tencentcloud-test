provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_alb_security_policy_capabilities is a region-scoped read-only
# data source (DescribeSecurityPolicyCapabilities, ALB v20251030). It takes no
# business input: the apply only queries the cloud and returns the TLS protocol
# versions supported by the current region together with the cipher suites each
# version supports. Nothing is created remotely, so terraform test teardown is
# a no-op and the case leaves no residue.
data "tencentcloud_alb_security_policy_capabilities" "all" {}

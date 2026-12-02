provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Single resource online case: real CreateInferenceDomain -> DescribeInferenceDomains
# (Read) -> OperateInferenceDomain Operation=Delete (Delete). The domain must
# already belong to the given zone (ownership verified in the console), so the
# case creates nothing extra and the destroy step fully removes the resource.
resource "tencentcloud_teo_inference_domain" "example-tfagentflow" {
  zone_id     = var.zone_id
  service_id  = var.service_id
  domain      = var.domain
  auth_switch = var.auth_switch
}

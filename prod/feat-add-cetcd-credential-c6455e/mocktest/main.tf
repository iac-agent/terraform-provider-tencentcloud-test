provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_cetcd_credential is an ephemeral resource: Terraform 1.11 has no
# way to mock ephemeral Open (override_resource/mock_provider do not support
# ephemeral resources) and a plan/apply would hit the real DescribeEtcdCredentials
# API. The block is therefore gated by enable_live_lookup so the offline mock
# suite validates the schema (which Terraform performs regardless of count)
# without performing a live cloud call.
ephemeral "tencentcloud_cetcd_credential" "example" {
  count       = var.enable_live_lookup ? 1 : 0
  instance_id = var.instance_id
}

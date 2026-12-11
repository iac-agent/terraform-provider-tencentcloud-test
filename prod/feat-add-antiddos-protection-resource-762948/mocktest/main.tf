provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_antiddos_protection_resource binds one six-part protection
# resource (qcs:: format) to an Anti-DDoS protection instance:
#   create -> ModifyProtectionResource(Mode=APPEND)
#   read   -> DescribeProtectionResources(ProtectionId) + match on Resource
#   delete -> ModifyProtectionResource(Mode=REMOVE)
# State id is the parent-first composite "<protection_id>#<resource>".
# Mock tests never reach the real cloud API.

# CVM instance binding with an explicit conflict strategy.
resource "tencentcloud_antiddos_protection_resource" "cvm" {
  protection_id     = "bgp-mock0001"
  resource          = "qcs::cvm:ap-guangzhou:uin/100000000001:instance/ins-mock0001"
  conflict_strategy = "REJECT"
}

# EIP binding: the optional conflict_strategy is omitted, so the provider must
# not write the cloud-side default (REJECT) back into it.
resource "tencentcloud_antiddos_protection_resource" "eip" {
  protection_id = "bgp-mock0002"
  resource      = "qcs::cvm:ap-guangzhou:uin/100000000001:eip/eip-mock0002"
}

# WAF binding: the other documented conflict_strategy enum value.
resource "tencentcloud_antiddos_protection_resource" "waf" {
  protection_id     = "bgp-mock0003"
  resource          = "qcs::waf:ap-guangzhou:uin/100000000001:waf/waf-mock0003"
  conflict_strategy = "FORCE"
}

output "cvm_id" {
  value = tencentcloud_antiddos_protection_resource.cvm.id
}

output "eip_id" {
  value = tencentcloud_antiddos_protection_resource.eip.id
}

output "waf_id" {
  value = tencentcloud_antiddos_protection_resource.waf.id
}

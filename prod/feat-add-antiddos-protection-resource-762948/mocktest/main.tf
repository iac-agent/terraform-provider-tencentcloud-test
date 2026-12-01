provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_antiddos_protection_resource binds one six-part protection
# resource (qcs:: prefix format) to an Anti-DDoS protection instance
# (ModifyProtectionResource with Mode=APPEND on create, Mode=REMOVE on delete,
# read back via DescribeProtectionResources). Its state id is the composite
# "<protection_id>#<resource>".

# CVM instance binding with an explicit conflict strategy.
resource "tencentcloud_antiddos_protection_resource" "cvm" {
  protection_id     = "bgp-mock0001"
  resource          = "qcs::cvm:ap-guangzhou:uin/100000000001:instance/ins-mock0001"
  conflict_strategy = "REJECT"
}

# EIP binding: the optional conflict_strategy is omitted, so it must stay unset
# (the cloud-side default REJECT is not written back into state).
resource "tencentcloud_antiddos_protection_resource" "eip" {
  protection_id = "bgp-mock0002"
  resource      = "qcs::cvm:ap-guangzhou:uin/100000000001:eip/eip-mock0002"
}

output "cvm_id" {
  value = tencentcloud_antiddos_protection_resource.cvm.id
}

output "eip_id" {
  value = tencentcloud_antiddos_protection_resource.eip.id
}

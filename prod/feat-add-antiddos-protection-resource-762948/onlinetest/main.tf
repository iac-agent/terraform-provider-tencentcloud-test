provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# OwnerUin of the execution credentials, required to build the six-part qcs::
# identifier the binding API expects. It is derived from the credentials unless
# the caller overrides it.
data "tencentcloud_user_info" "this" {}

locals {
  # Fixed suffix so the object created by this test can never collide with an
  # existing resource of the executing account.
  suffix = "-tfagentflow"

  owner_uin = coalesce(var.owner_uin, data.tencentcloud_user_info.this.owner_uin)

  # Six-part protection resource identifier of the EIP created below:
  # qcs::<product>:<region>:uin/<uin>:<type>/<id>
  protected_resource = "qcs::cvm:${var.region}:uin/${local.owner_uin}:eip/${tencentcloud_eip.protected.id}"
}

# The protected cloud resource is created by this test (pay-by-traffic EIP, the
# cheapest destroyable target) so the binding never touches a pre-existing
# resource; it is released again when the test finishes.
resource "tencentcloud_eip" "protected" {
  name                       = "${var.name_prefix}${local.suffix}"
  type                       = "EIP"
  internet_charge_type       = "TRAFFIC_POSTPAID_BY_HOUR"
  internet_max_bandwidth_out = 1
}

# tencentcloud_antiddos_protection_resource is an attachment resource: it binds
# one cloud resource (six-part qcs:: identifier) to an existing Anti-DDoS
# protection instance.
#   create -> ModifyProtectionResource (Mode=APPEND)
#   read   -> DescribeProtectionResources (addressed by protection_id, matched
#             on Resource)
#   delete -> ModifyProtectionResource (Mode=REMOVE) — this only unbinds the
#             protection relation, the protected cloud resource itself is never
#             deleted by the provider.
# State id is the composite "<protection_id>#<resource>".
#
# Every attribute (protection_id / resource / conflict_strategy) is
# RequiresReplace, so the resource has no in-place update path: changing one
# rebinds (destroy + create) instead of calling Update.
resource "tencentcloud_antiddos_protection_resource" "example" {
  protection_id     = var.protection_id
  resource          = local.protected_resource
  conflict_strategy = "REJECT"
}

output "protection_resource_id" {
  value = tencentcloud_antiddos_protection_resource.example.id
}

output "protected_resource" {
  value = local.protected_resource
}

output "eip_id" {
  value = tencentcloud_eip.protected.id
}

output "owner_uin" {
  value = local.owner_uin
}

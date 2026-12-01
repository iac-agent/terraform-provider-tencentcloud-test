provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_antiddos_protection_resource is an attachment resource: it binds
# one cloud resource (six-part qcs:: identifier) to an existing Anti-DDoS
# protection instance.
#   create -> ModifyProtectionResource (Mode=APPEND)
#   read   -> DescribeProtectionResources (addressed by protection_id)
#   delete -> ModifyProtectionResource (Mode=REMOVE) — this only unbinds the
#             protection relation, the protected cloud resource itself is never
#             deleted.
# The state id is the composite "<protection_id>#<resource>".
#
# The protection instance and the protected cloud resource are supplied by the
# caller on purpose: the provider ships no protection-instance resource, and the
# protected cloud resource must survive the test. Nothing else in the account is
# touched — `terraform test` creates the binding and removes it again on
# destroy, so the run leaves no residue.
resource "tencentcloud_antiddos_protection_resource" "example" {
  protection_id     = var.protection_id
  resource          = var.protected_resource
  conflict_strategy = "REJECT"
}

output "protection_resource_id" {
  value = tencentcloud_antiddos_protection_resource.example.id
}

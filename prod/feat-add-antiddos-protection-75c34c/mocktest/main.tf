provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_antiddos_protection manages an Anti-DDoS protection instance
# (CreateProtection / ModifyProtection / DeleteProtection, read back via
# DescribeProtections). Its state id is the ProtectionId returned by
# CreateProtection.
#
# Schema (authoritative data for api 2025-09-03):
#   id               computed
#   name             required, updatable in place (ModifyProtection)
#   protection_level optional + computed, force new (RequiresReplace)
#   tags             optional list of { tag_key, tag_value }, force new

# Full configuration: name + protection_level + tags (two entries), i.e. every
# writable attribute of the resource.
resource "tencentcloud_antiddos_protection" "full" {
  name             = var.protection_name
  protection_level = "advanced"

  tags = [
    {
      tag_key   = "env"
      tag_value = "test"
    },
    {
      tag_key   = "owner"
      tag_value = "iacp",
    },
  ]
}

# Minimal configuration: only the Required attribute `name`; the Optional
# protection_level and tags stay unset.
resource "tencentcloud_antiddos_protection" "minimal" {
  name = "tf-mock-protection-minimal"
}

output "full_id" {
  value = tencentcloud_antiddos_protection.full.id
}

output "minimal_id" {
  value = tencentcloud_antiddos_protection.minimal.id
}

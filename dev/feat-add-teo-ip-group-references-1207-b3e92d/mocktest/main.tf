provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Static configuration: both Required arguments (zone_id / group_id) supplied
# literally, matching the shape of the documented example.
data "tencentcloud_teo_ip_group_references_1207" "example" {
  zone_id  = "zone-mock1207"
  group_id = 38300
}

# Argument wiring through input variables (no interpolation tricks, only a
# plain reference so the plan/apply path stays deterministic under override).
data "tencentcloud_teo_ip_group_references_1207" "from_vars" {
  zone_id  = var.zone_id
  group_id = var.group_id
}

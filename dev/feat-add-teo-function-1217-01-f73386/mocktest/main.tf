provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# Configuration shapes of tencentcloud_teo_function_1217_01
# (CreateFunction / DescribeFunctions / ModifyFunction / DeleteFunction,
#  TEO v20220901).
#
# Authoritative schema:
#   zone_id     string  Required  (RequiresReplace)
#   name        string  Required  (RequiresReplace)
#   content     string  Required
#   remark      string  Optional+Computed
#   id          string  Computed  (`zone_id#function_id`)
#   function_id string  Computed
# ---------------------------------------------------------------------------

# Required arguments only: remark stays unset (Optional+Computed).
resource "tencentcloud_teo_function_1217_01" "minimal" {
  zone_id = "zone-mock1217"
  name    = "tf-mock-minimal"
  content = "addEventListener('fetch', e => { e.respondWith(new Response('hello')); });"
}

# All arguments including the Optional remark, wired through variables so the
# string attributes go through the variable path as well.
resource "tencentcloud_teo_function_1217_01" "full" {
  zone_id = var.zone_id
  name    = var.name
  content = var.content
  remark  = "created by mock test 1217"
}

output "minimal_id" {
  value = tencentcloud_teo_function_1217_01.minimal.id
}

output "minimal_function_id" {
  value = tencentcloud_teo_function_1217_01.minimal.function_id
}

output "full_id" {
  value = tencentcloud_teo_function_1217_01.full.id
}

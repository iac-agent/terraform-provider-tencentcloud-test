provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# Configuration shapes of data.tencentcloud_teo_functions_1215_01
# (DescribeFunctions, TEO v20220901).
#
# Required: zone_id (string).
# Optional: function_ids (list(string)), filters (list(object) { name, values }).
# Computed: id (random token) + functions (list(object)) with
#   function_id, zone_id, name, remark, content, domain,
#   domain_compliance_restrictions (list(object) { reason, region }),
#   create_time, update_time.
# ---------------------------------------------------------------------------

# Only the Required argument is supplied: every Optional argument stays unset.
data "tencentcloud_teo_functions_1215_01" "minimal" {
  zone_id = "zone-mock1215"
}

# Literal arguments: function_ids + filters (nested list of objects).
data "tencentcloud_teo_functions_1215_01" "full" {
  zone_id      = "zone-mock1215"
  function_ids = ["fn-mock0001", "fn-mock0002"]

  filters = [
    {
      name   = "name"
      values = ["tf-mock-fn"]
    },
    {
      name   = "remark"
      values = ["created by mock test"]
    },
  ]
}

# Same arguments wired through input variables, so the list-of-string
# conversions of function_ids and filters[].values go through the variable path.
data "tencentcloud_teo_functions_1215_01" "from_vars" {
  zone_id      = var.zone_id
  function_ids = var.function_ids
}

# Outputs: the projections below force Terraform to resolve the computed
# object types (functions[].function_id, functions[].domain,
# functions[].domain_compliance_restrictions[].reason) at type-check time,
# which is the part of the schema a mock test can really validate.
output "minimal_function_count" {
  value = length(data.tencentcloud_teo_functions_1215_01.minimal.functions)
}

output "full_function_ids" {
  value = [for f in data.tencentcloud_teo_functions_1215_01.full.functions : f.function_id]
}

output "full_function_domains" {
  value = [for f in data.tencentcloud_teo_functions_1215_01.full.functions : f.domain]
}

output "full_compliance_reasons" {
  value = flatten([
    for f in data.tencentcloud_teo_functions_1215_01.full.functions : [
      for r in f.domain_compliance_restrictions : r.reason
    ]
  ])
}

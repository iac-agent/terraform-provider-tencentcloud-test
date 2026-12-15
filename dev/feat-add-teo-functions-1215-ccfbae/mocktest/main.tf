provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Minimal query: only the required zone_id, all optional filters omitted.
data "tencentcloud_teo_functions_1215" "minimal" {
  zone_id = "zone-mock0001"
}

# Query with the optional function_ids and filters arguments populated.
data "tencentcloud_teo_functions_1215" "filtered" {
  zone_id      = "zone-mock0001"
  function_ids = ["ef-mock0001", "ef-mock0002"]
  filters = [
    {
      name   = "name"
      values = ["mock-function"]
    },
    {
      name   = "remark"
      values = ["mock-remark"]
    },
  ]
}

output "minimal_functions_count" {
  value = length(data.tencentcloud_teo_functions_1215.minimal.functions)
}

output "filtered_function_ids" {
  value = [for f in data.tencentcloud_teo_functions_1215.filtered.functions : f.function_id]
}

output "filtered_first_function_domain" {
  value = length(data.tencentcloud_teo_functions_1215.filtered.functions) > 0 ? data.tencentcloud_teo_functions_1215.filtered.functions[0].domain : ""
}

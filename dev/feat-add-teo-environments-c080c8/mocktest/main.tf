provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Minimal query: only the required zone_id is given, result_output_file stays
# unset (schema level check, exercised by a plan run).
data "tencentcloud_teo_environments" "minimal" {
  zone_id = var.zone_id
}

# Same query with the optional result_output_file configured.
data "tencentcloud_teo_environments" "with_output_file" {
  zone_id            = var.zone_id
  result_output_file = "/tmp/teo_environments_mock.json"
}

# Derived values over the computed env_infos list, used to verify that
# references to the nested source_version attribute resolve.
output "minimal_env_ids" {
  description = "Environment ids returned by the minimal query."
  value       = [for env in data.tencentcloud_teo_environments.minimal.env_infos : env.env_id]
}

output "source_versions" {
  description = "source_version of every effective config group version."
  value = flatten([
    for env in data.tencentcloud_teo_environments.minimal.env_infos : [
      for ver in env.current_config_group_version_infos : ver.source_version
    ]
  ])
}

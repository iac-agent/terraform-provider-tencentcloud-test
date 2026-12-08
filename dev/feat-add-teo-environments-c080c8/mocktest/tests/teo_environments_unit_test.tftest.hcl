# Apply-level tests for the tencentcloud_teo_environments data source.
override_data {
  target = data.tencentcloud_teo_environments.minimal
  values = {
    id      = "mock-teo-environments-minimal"
    zone_id = "zone-mock-env-0001"
    env_infos = [
      {
        env_id      = "env-mock0001"
        env_type    = "production"
        status      = "running"
        scope       = ["ALL"]
        create_time = "2025-12-01T00:00:00Z"
        update_time = "2025-12-02T00:00:00Z"
        current_config_group_version_infos = [
          {
            version_id     = "version-mock0001"
            version_number = "1"
            group_id       = "cg-mock0001"
            group_type     = "l7_acceleration"
            description    = "mock version"
            status         = "active"
            source_version = "version-mock0000"
            create_time    = "2025-12-01T00:00:00Z"
          }
        ]
      }
    ]
  }
}

override_data {
  target = data.tencentcloud_teo_environments.with_output_file
  values = {
    id                 = "mock-teo-environments-with-output-file"
    zone_id            = "zone-mock-env-0001"
    result_output_file = "/tmp/teo_environments_mock.json"
  }
}

run "apply_minimal_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_teo_environments.minimal.id == "mock-teo-environments-minimal"
    error_message = "the data source id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_teo_environments.minimal.env_infos[0].current_config_group_version_infos[0].source_version == "version-mock0000"
    error_message = "source_version of the effective config group version should be readable"
  }

  assert {
    condition     = data.tencentcloud_teo_environments.with_output_file.id == "mock-teo-environments-with-output-file" && data.tencentcloud_teo_environments.with_output_file.result_output_file == "/tmp/teo_environments_mock.json"
    error_message = "the result_output_file variant should be accepted in an apply cycle"
  }

  assert {
    condition     = length(output.source_versions) == 1 && output.source_versions[0] == "version-mock0000"
    error_message = "the source_version projection over env_infos should resolve"
  }
}

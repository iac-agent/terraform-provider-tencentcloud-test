# Schema-level tests for the tencentcloud_teo_environments data source
# (DescribeEnvironments, TEO v2022-09-01).
mock_provider "tencentcloud" {}

run "plan_required_zone_only" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_environments.minimal.zone_id == "zone-mock-env-0001"
    error_message = "zone_id should keep the interpolated variable value"
  }

  assert {
    condition     = data.tencentcloud_teo_environments.minimal.result_output_file == null
    error_message = "result_output_file should stay null when omitted"
  }
}

run "plan_with_result_output_file" {
  command = plan

  assert {
    condition     = data.tencentcloud_teo_environments.with_output_file.result_output_file == "/tmp/teo_environments_mock.json"
    error_message = "result_output_file should keep the configured path"
  }
}

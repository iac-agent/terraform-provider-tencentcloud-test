# Schema-level mock tests for the tencentcloud_cetcd_credential ephemeral resource
# (DescribeEtcdCredentials, cetcd v20220325): required input instance_id and
# computed sensitive output credentials[].ca_cert/cert/key.
#
# Terraform 1.11 test mocking (override_resource / mock_provider) does not
# support ephemeral resources, and any plan/apply that instantiates the block
# calls the real cloud API. The ephemeral block is gated by enable_live_lookup
# so plan still runs the provider's schema validation for the full block
# (required attributes, attribute types, unknown-attribute checks) without a
# live call. Negative schema checks live in ./run_negatives.sh via
# `terraform validate`.

run "plan_credential_schema_accepts_instance_id" {
  command = plan

  variables {
    instance_id        = "etcd-mock0001"
    enable_live_lookup = false
  }
}

run "plan_credential_schema_default_instance_id" {
  command = plan
}

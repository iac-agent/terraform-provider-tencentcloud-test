# Online tests for the tencentcloud_cetcd_credential ephemeral resource
# (Open -> DescribeEtcdCredentials, cetcd v2022-03-25).
#
# No override_resource / mock values are used: every run block opens the
# ephemeral resource against the real cloud API and asserts the actual
# DescribeEtcdCredentials response. The lookup key (existing etcd instance id)
# comes from the dependency variable `instance_id` (TF_VAR_instance_id).

run "open_credentials_basic" {
  command = apply

  assert {
    condition     = var.instance_id != ""
    error_message = "instance_id must be provided by the dependency form (existing etcd-xxxxxxxx instance id)"
  }

  assert {
    condition     = ephemeral.tencentcloud_cetcd_credential.this.instance_id == var.instance_id
    error_message = "instance_id should be echoed back in the ephemeral result"
  }

  assert {
    condition     = ephemeral.tencentcloud_cetcd_credential.this.credentials != null && length(ephemeral.tencentcloud_cetcd_credential.this.credentials) > 0
    error_message = "DescribeEtcdCredentials should return at least one access credential for an existing etcd instance"
  }

  assert {
    condition = alltrue([
      for c in ephemeral.tencentcloud_cetcd_credential.this.credentials :
      c.ca_cert != null && c.ca_cert != ""
    ])
    error_message = "every credential item should contain a non-empty CA certificate (ca_cert)"
  }

  assert {
    condition = alltrue([
      for c in ephemeral.tencentcloud_cetcd_credential.this.credentials :
      c.cert != null && c.cert != ""
    ])
    error_message = "every credential item should contain a non-empty client certificate (cert)"
  }

  assert {
    condition = alltrue([
      for c in ephemeral.tencentcloud_cetcd_credential.this.credentials :
      c.key != null && c.key != ""
    ])
    error_message = "every credential item should contain a non-empty private key (key)"
  }
}

run "open_credentials_repeated" {
  command = apply

  assert {
    condition     = ephemeral.tencentcloud_cetcd_credential.this.instance_id == var.instance_id
    error_message = "repeated Open should keep the same lookup key instance_id"
  }

  assert {
    condition     = ephemeral.tencentcloud_cetcd_credential.this.credentials != null && length(ephemeral.tencentcloud_cetcd_credential.this.credentials) > 0
    error_message = "repeated Open should still return a non-empty credentials list"
  }

  assert {
    condition = alltrue([
      for c in ephemeral.tencentcloud_cetcd_credential.this.credentials :
      c.ca_cert != null && c.cert != null && c.key != null
    ])
    error_message = "repeated Open should return fully populated ca_cert / cert / key fields"
  }
}

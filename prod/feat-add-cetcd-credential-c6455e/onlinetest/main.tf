provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for the tencentcloud_cetcd_credential ephemeral resource
# (Open -> DescribeEtcdCredentials, cetcd v2022-03-25).
#
# The resource only reads the access credentials (CA cert / client cert /
# private key) of an existing etcd instance; it has no cloud-side side effects,
# creates nothing and needs no destroy. The etcd instance itself is not
# manageable by this provider build (no cetcd instance resource), so its id is
# injected as the dependency variable `instance_id` (TF_VAR_instance_id).
ephemeral "tencentcloud_cetcd_credential" "this" {
  instance_id = var.instance_id

  lifecycle {
    precondition {
      condition     = var.instance_id != ""
      error_message = "instance_id must be filled in the dependency form: DescribeEtcdCredentials needs the id of an existing CETCD instance (etcd-xxxxxxxx) owned by the execution credentials."
    }
  }
}

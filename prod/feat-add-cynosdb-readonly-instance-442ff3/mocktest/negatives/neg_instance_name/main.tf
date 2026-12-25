provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `instance_name` is the second Required argument of
# tencentcloud_cynosdb_readonly_instance (the changed field wired to
# AddInstances.InstanceName, Required, ForceNew). Verified from the command line
# because a missing Required argument is a Terraform core configuration error
# that `expect_failures` cannot capture:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
resource "tencentcloud_cynosdb_readonly_instance" "neg_instance_name" {
  cluster_id = "cynosdbmysql-mockcluster-neg"
  # instance_name intentionally omitted.
}

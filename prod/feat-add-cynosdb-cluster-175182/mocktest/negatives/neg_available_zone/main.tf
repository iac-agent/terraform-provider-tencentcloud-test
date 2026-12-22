provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `available_zone` is the first Required argument of
# tencentcloud_cynosdb_cluster (CreateClusters.Zone, Required).
#
# Verified from the command line because a missing Required argument is a
# Terraform core configuration error that `expect_failures` cannot capture:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
resource "tencentcloud_cynosdb_cluster" "neg_available_zone" {
  # available_zone intentionally omitted.
  vpc_id       = "vpc-neg00001"
  subnet_id    = "subnet-neg00001"
  db_type      = "MYSQL"
  db_version   = "5.7"
  cluster_name = "tf-neg-cynosdb"
  password     = "CynosDB@Neg123"
  auto_voucher = 1
}

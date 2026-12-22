provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case for the newly added `auto_voucher` argument
# (Optional, Int): a non-convertible value must be rejected by the schema.
# Verified from the command line:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error indicating a number is required.
resource "tencentcloud_cynosdb_cluster" "neg_auto_voucher_type" {
  available_zone = "ap-guangzhou-4"
  vpc_id         = "vpc-neg00002"
  subnet_id      = "subnet-neg00002"
  db_type        = "MYSQL"
  db_version     = "5.7"
  cluster_name   = "tf-neg-cynosdb-type"
  password       = "CynosDB@Neg123"
  auto_voucher   = "abc"
}

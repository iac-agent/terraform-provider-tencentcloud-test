provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full config: all Required arguments (available_zone / vpc_id / subnet_id /
# db_type / db_version / cluster_name / password) plus the new Optional
# `auto_voucher` argument (CreateClusters.AutoVoucher, Int, default 0) and a
# couple of other Optional arguments.
resource "tencentcloud_cynosdb_cluster" "full" {
  available_zone = "ap-guangzhou-4"
  vpc_id         = "vpc-mock00001"
  subnet_id      = "subnet-mock00001"
  db_type        = "MYSQL"
  db_version     = "5.7"
  cluster_name   = "tf-mock-cynosdb-full"
  password       = "CynosDB@Mock123"

  port           = 3306
  instance_count = 1
  charge_type    = "POSTPAID_BY_HOUR"
  auto_voucher   = 1
}

# Minimal config: only the Required arguments; `auto_voucher` omitted (Optional,
# default 0) must still be accepted during plan.
resource "tencentcloud_cynosdb_cluster" "minimal" {
  available_zone = "ap-guangzhou-3"
  vpc_id         = "vpc-mock00002"
  subnet_id      = "subnet-mock00002"
  db_type        = "MYSQL"
  db_version     = "8.0"
  cluster_name   = "tf-mock-cynosdb-minimal"
  password       = "CynosDB@Mock123"
}

output "full_id" {
  value = tencentcloud_cynosdb_cluster.full.id
}

output "minimal_id" {
  value = tencentcloud_cynosdb_cluster.minimal.id
}

output "full_auto_voucher" {
  value = tencentcloud_cynosdb_cluster.full.auto_voucher
}

output "minimal_auto_voucher" {
  value = tencentcloud_cynosdb_cluster.minimal.auto_voucher
}

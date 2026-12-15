provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Query the list of etcd supported regions.
# DescribeEtcdRegions takes no request parameters, so a single data block is enough.
data "tencentcloud_cetcd_regions" "all" {}

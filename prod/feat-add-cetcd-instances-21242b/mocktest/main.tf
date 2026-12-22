provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Query all etcd instances (all query inputs optional).
data "tencentcloud_cetcd_instances" "all" {}

# Query by instance_ids.
data "tencentcloud_cetcd_instances" "by_ids" {
  instance_ids = ["etcd-12345", "etcd-67890"]
}

# Query by filters (vpc-id).
data "tencentcloud_cetcd_instances" "by_filters" {
  filters = [
    {
      name   = "vpc-id"
      values = ["vpc-12345"]
    }
  ]
}

output "all_id" {
  value = data.tencentcloud_cetcd_instances.all.id
}

output "all_etcds" {
  value = data.tencentcloud_cetcd_instances.all.etcds
}

output "by_ids_instance_count" {
  value = length(data.tencentcloud_cetcd_instances.by_ids.etcds)
}

output "by_filters_id" {
  value = data.tencentcloud_cetcd_instances.by_filters.id
}

provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# CDB audit cloud product log collection task (v2 resource, CreateCloudProductLogCollection)
resource "tencentcloud_cls_cloud_product_log_task_v2" "cdb_audit" {
  instance_id          = "cdb-10000001"
  assumer_name         = "CDB"
  log_type             = "CDB-AUDIT"
  cloud_product_region = "gz"
  cls_region           = "ap-guangzhou"
  logset_name          = "tf-mock-logset-cdb"
  topic_name           = "tf-mock-topic-cdb"
}

# BH filelog task using explicit logset_id / topic_id
resource "tencentcloud_cls_cloud_product_log_task_v2" "bh_filelog" {
  instance_id          = "bh-mock-instance-01"
  assumer_name         = "BH"
  log_type             = "BH-FILELOG"
  cloud_product_region = "general-polaris"
  cls_region           = "ap-guangzhou"
  logset_id            = "logset-9d8c7b6a"
  topic_id             = "topic-0f1e2d3c"
}

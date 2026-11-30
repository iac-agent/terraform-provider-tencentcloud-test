provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Basic cloud product log collection task (CDB-AUDIT)
resource "tencentcloud_cls_cloud_product_log_task" "basic" {
  instance_id          = "cdb-10000001"
  assumer_name         = "CDB"
  log_type             = "CDB-AUDIT"
  cloud_product_region = "gz"
  cls_region           = "ap-guangzhou"
  logset_name          = "tf-mock-logset-basic"
  topic_name           = "tf-mock-topic-basic"

  tags {
    key   = "createdBy"
    value = "terraform"
  }

  topic_config {
    encryption      = 0
    partition_count = 2
    auto_split      = true
    storage_type    = "hot"
    period          = 10
    describes       = "tf-mock-topic"
  }
}

# Minimal task (APIS-ACCESS) with extend in override
resource "tencentcloud_cls_cloud_product_log_task" "minimal" {
  instance_id          = "cls-mock-apis-instance"
  assumer_name         = "APIS"
  log_type             = "APIS-ACCESS"
  cloud_product_region = "gz"
  cls_region           = "ap-guangzhou"
  logset_name          = "tf-mock-logset-apis"
  topic_name           = "tf-mock-topic-apis"
}

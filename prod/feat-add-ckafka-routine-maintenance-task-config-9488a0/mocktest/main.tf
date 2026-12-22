provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Minimal configuration: only the three Required arguments
# (instance_id / maintenance_type / maintenance_subtype).
resource "tencentcloud_ckafka_routine_maintenance_task_config" "minimal" {
  instance_id         = "ckafka-mock0002"
  maintenance_type    = "ANALYSIS"
  maintenance_subtype = "MESSAGE_RETENTION_PERIOD"
}

# Full configuration: every Optional attribute set plus the timeouts block.
resource "tencentcloud_ckafka_routine_maintenance_task_config" "full" {
  instance_id         = "ckafka-mock0001"
  maintenance_type    = "QUOTA"
  maintenance_subtype = "INSTANCE_STORAGE_CAPACITY"
  topic_name          = "tf-mock-topic"
  configure_threshold = 80
  configure_step_size = 10
  configure_limit     = 100
  planned_time        = 3600
  extra_config        = "{\"key\":\"value\"}"
  status              = 0
  week                = "1,2,3"

  timeouts {
    create = "15m"
    update = "15m"
  }
}

output "minimal_id" {
  value = tencentcloud_ckafka_routine_maintenance_task_config.minimal.id
}

output "full_locator" {
  value = "ckafka-mock0001:${tencentcloud_ckafka_routine_maintenance_task_config.full.maintenance_type}"
}

provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full configuration: every CreateEtcdInstance input parameter of the
# authoritative data (name / vpc_id / service_subnet_id / subnet_ids /
# etcd_version / size / description / cpu / mem / storage_type /
# advanced_settings.{security_settings,auto_compaction_settings,
# backup_settings,custom_domains}) is exercised. Create calls
# CreateEtcdInstance, read calls DescribeEtcdInstances, completion is polled
# through DescribeEtcdTasks.
resource "tencentcloud_cetcd_etcd_instance" "full" {
  name              = var.instance_name
  vpc_id            = var.vpc_id
  service_subnet_id = "subnet-mock0001"
  subnet_ids        = ["subnet-mock0002"]
  etcd_version      = "3.5.9"
  size              = var.size
  description       = var.description
  cpu               = 2
  mem               = 4
  storage_type      = "CLOUD_SSD"

  advanced_settings = {
    security_settings = {
      https            = true
      client_cert_auth = false
    }
    auto_compaction_settings = {
      auto_compaction_mode      = "periodic"
      auto_compaction_retention = "1h"
    }
    backup_settings = {
      backup_interval  = 86400
      max_backup_count = 7
      cos_bucket_name  = "tf-mock-bucket"
    }
    custom_domains = "etcd.example.com"
  }

  tags = [
    {
      key   = "createdBy"
      value = "terraform"
    },
  ]
  deletion_protection = true
  enable_auth         = true
  enable_delete_cos   = false

  timeouts {
    create = "30m"
    update = "30m"
    delete = "30m"
  }
}

# Minimal configuration: only the three Required parameters. All
# Optional+Computed attributes and all Optional blocks are omitted and filled
# from the mocked read-back.
resource "tencentcloud_cetcd_etcd_instance" "minimal" {
  name         = "tf-mock-etcd-minimal"
  vpc_id       = "vpc-mock0001"
  etcd_version = "3.5.9"
}

# Prepaid configuration exercising the remaining schema branches:
# monitor_settings.prometheus_creation_param (nested Required attributes),
# charge_type PREPAID + charge_prepaid, security_group_ids and disk_size.
resource "tencentcloud_cetcd_etcd_instance" "monitored" {
  name              = "tf-mock-etcd-monitored"
  vpc_id            = "vpc-mock0001"
  service_subnet_id = "subnet-mock0001"
  subnet_ids        = ["subnet-mock0002"]
  etcd_version      = "3.5.9"
  size              = 3
  storage_type      = "CLOUD_SSD"
  disk_size         = 50

  advanced_settings = {
    monitor_settings = {
      prometheus_creation_param = {
        subnet_id         = "subnet-mock0003"
        data_retention    = 15
        grafana_user_name = "tf-mock-grafana"
        grafana_password  = "tf-mock-grafana-pass"
      }
    }
  }

  security_group_ids = ["sg-mock0001"]
  charge_type        = "PREPAID"

  charge_prepaid = {
    period     = 1
    renew_flag = "NOTIFY_AND_AUTO_RENEW"
  }
}

output "instance_ids" {
  description = "IDs of the mocked etcd instances."
  value = [
    tencentcloud_cetcd_etcd_instance.full.id,
    tencentcloud_cetcd_etcd_instance.minimal.id,
    tencentcloud_cetcd_etcd_instance.monitored.id,
  ]
}

output "full_endpoint" {
  description = "Access endpoint reported by the mocked etcd instance."
  value       = tencentcloud_cetcd_etcd_instance.full.endpoint
}

output "full_member_zones" {
  description = "Availability zones of the mocked etcd members."
  value       = [for m in tencentcloud_cetcd_etcd_instance.full.members : m.zone]
}

output "name_by_id" {
  description = "Lookup name -> id over the mocked instances."
  value = {
    for inst in [tencentcloud_cetcd_etcd_instance.full, tencentcloud_cetcd_etcd_instance.minimal, tencentcloud_cetcd_etcd_instance.monitored] : inst.name => inst.id
  }
}

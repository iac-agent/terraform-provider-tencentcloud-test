provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Native node pool covering the schema version field list (ResourceParamSchema):
# top-level cluster_id / name / type / labels / taints / tags /
# deletion_protection / unschedulable and the required native block
# (scaling / subnet_ids / instance_charge_type / system_disk / instance_types /
# security_group_ids), created via CreateNodePool.
resource "tencentcloud_kubernetes_native_node_pool" "full" {
  cluster_id          = "cls-full0001"
  name                = "tf-mock-native-pool-full"
  type                = "Native"
  deletion_protection = true
  unschedulable       = false

  labels {
    name  = "env"
    value = "mocktest"
  }

  taints {
    key    = "dedicated"
    value  = "tf-mock"
    effect = "NoSchedule"
  }

  tags {
    resource_type = "machine"
    tags {
      key   = "team"
      value = "iac"
    }
  }

  native {
    scaling {
      min_replicas  = 1
      max_replicas  = 5
      create_policy = "ZonePriority"
    }

    subnet_ids           = ["subnet-full0001", "subnet-full0002"]
    instance_charge_type = "POSTPAID_BY_HOUR"
    instance_types       = ["S5.MEDIUM4"]

    system_disk {
      disk_type = "CLOUD_SSD"
      disk_size = 50
    }

    security_group_ids = ["sg-full0001"]
    auto_repair        = true
  }
}

# Minimal postpaid native node pool without scaling / labels / taints / tags,
# to exercise the required-only subset of the schema.
resource "tencentcloud_kubernetes_native_node_pool" "minimal" {
  cluster_id = "cls-mini0001"
  name       = "tf-mock-native-pool-mini"
  type       = "Native"

  native {
    subnet_ids           = ["subnet-mini0001"]
    instance_charge_type = "POSTPAID_BY_HOUR"
    instance_types       = ["S5.LARGE8"]

    system_disk {
      disk_type = "CLOUD_PREMIUM"
      disk_size = 100
    }

    security_group_ids = ["sg-mini0001"]
  }
}

# Prepaid native node pool, exercising instance_charge_prepaid and the
# computed scaling block read back from the cloud.
resource "tencentcloud_kubernetes_native_node_pool" "prepaid" {
  cluster_id = "cls-prep0001"
  name       = "tf-mock-native-pool-prepaid"
  type       = "Native"

  native {
    scaling {
      min_replicas  = 2
      max_replicas  = 10
      create_policy = "ZoneEquality"
    }

    subnet_ids           = ["subnet-prep0001"]
    instance_charge_type = "PREPAID"
    instance_types       = ["S5.XLARGE16"]

    system_disk {
      disk_type = "CLOUD_BSSD"
      disk_size = 60
    }

    security_group_ids = ["sg-prep0001"]

    instance_charge_prepaid {
      period     = 12
      renew_flag = "NOTIFY_AND_AUTO_RENEW"
    }
  }
}

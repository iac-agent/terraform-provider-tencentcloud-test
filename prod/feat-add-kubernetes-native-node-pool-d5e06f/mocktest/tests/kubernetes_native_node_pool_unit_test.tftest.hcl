# Mock tests for tencentcloud_kubernetes_native_node_pool
# (CreateNodePool / ModifyNodePool / DescribeNodePool, TKE v2022-05-01).
#
# Mock strategy:
# - override_resource replaces the real cloud Create -> Read round trip with
#   self-consistent fake cloud values. The resource ID is the composite
#   "<cluster_id>#<node_pool_id>" (see provider d.SetId), and state mirrors
#   what DescribeKubernetesNativeNodePoolById would return.
# - Assertions verify that the configured request values survive into state
#   and that cloud-returned fields match the overridden mock values.

override_resource {
  target = tencentcloud_kubernetes_native_node_pool.full
  values = {
    id                  = "cls-full0001#np-full0001"
    cluster_id          = "cls-full0001"
    name                = "tf-mock-native-pool-full"
    type                = "Native"
    deletion_protection = true
    unschedulable       = false
    life_state          = "Running"
    labels = [{
      name  = "env"
      value = "mocktest"
    }]
    taints = [{
      key    = "dedicated"
      value  = "tf-mock"
      effect = "NoSchedule"
    }]
    tags = [{
      resource_type = "machine"
      tags = [{
        key   = "team"
        value = "iac"
      }]
    }]
    native = {
      scaling = [{
        min_replicas  = 1
        max_replicas  = 5
        create_policy = "ZonePriority"
      }]
      subnet_ids           = ["subnet-full0001", "subnet-full0002"]
      instance_charge_type = "POSTPAID_BY_HOUR"
      instance_types       = ["S5.MEDIUM4"]
      system_disk = [{
        disk_type = "CLOUD_SSD"
        disk_size = 50
      }]
      security_group_ids = ["sg-full0001"]
      auto_repair        = true
    }
  }
}

override_resource {
  target = tencentcloud_kubernetes_native_node_pool.minimal
  values = {
    id                  = "cls-mini0001#np-mini0001"
    cluster_id          = "cls-mini0001"
    name                = "tf-mock-native-pool-mini"
    type                = "Native"
    deletion_protection = false
    unschedulable       = false
    life_state          = "Running"
    labels              = null
    taints              = null
    tags                = null
    native = {
      scaling              = null
      subnet_ids           = ["subnet-mini0001"]
      instance_charge_type = "POSTPAID_BY_HOUR"
      instance_types       = ["S5.LARGE8"]
      system_disk = [{
        disk_type = "CLOUD_PREMIUM"
        disk_size = 100
      }]
      security_group_ids = ["sg-mini0001"]
      auto_repair        = null
    }
  }
}

override_resource {
  target = tencentcloud_kubernetes_native_node_pool.prepaid
  values = {
    id                  = "cls-prep0001#np-prep0001"
    cluster_id          = "cls-prep0001"
    name                = "tf-mock-native-pool-prepaid"
    type                = "Native"
    deletion_protection = false
    unschedulable       = false
    life_state          = "Running"
    labels              = null
    taints              = null
    tags                = null
    native = {
      scaling = [{
        min_replicas  = 2
        max_replicas  = 10
        create_policy = "ZoneEquality"
      }]
      subnet_ids           = ["subnet-prep0001"]
      instance_charge_type = "PREPAID"
      instance_types       = ["S5.XLARGE16"]
      system_disk = [{
        disk_type = "CLOUD_BSSD"
        disk_size = 60
      }]
      security_group_ids = ["sg-prep0001"]
      instance_charge_prepaid = [{
        period     = 12
        renew_flag = "NOTIFY_AND_AUTO_RENEW"
      }]
    }
  }
}

run "create_full_native_node_pool" {
  command = apply

  assert {
    condition     = tencentcloud_kubernetes_native_node_pool.full.id == "cls-full0001#np-full0001"
    error_message = "resource id should be the composite \"<cluster_id>#<node_pool_id>\" returned by CreateNodePool"
  }

  assert {
    condition     = tencentcloud_kubernetes_native_node_pool.full.cluster_id == "cls-full0001" && tencentcloud_kubernetes_native_node_pool.full.type == "Native" && tencentcloud_kubernetes_native_node_pool.full.name == "tf-mock-native-pool-full"
    error_message = "cluster_id / type / name should keep the configured values"
  }

  assert {
    condition     = contains(tencentcloud_kubernetes_native_node_pool.full.labels, {name = "env", value = "mocktest"})
    error_message = "labels should keep the configured key/value pair"
  }

  assert {
    condition     = length(tencentcloud_kubernetes_native_node_pool.full.taints) == 1 && tencentcloud_kubernetes_native_node_pool.full.taints[0].key == "dedicated" && tencentcloud_kubernetes_native_node_pool.full.taints[0].effect == "NoSchedule"
    error_message = "taints should keep the configured key/effect"
  }

  assert {
    condition     = tencentcloud_kubernetes_native_node_pool.full.deletion_protection == true && tencentcloud_kubernetes_native_node_pool.full.unschedulable == false
    error_message = "deletion_protection / unschedulable should match the overridden mock values returned by the cloud"
  }

  assert {
    condition     = tencentcloud_kubernetes_native_node_pool.full.native[0].instance_charge_type == "POSTPAID_BY_HOUR" && tencentcloud_kubernetes_native_node_pool.full.native[0].system_disk[0].disk_type == "CLOUD_SSD" && tencentcloud_kubernetes_native_node_pool.full.native[0].system_disk[0].disk_size == 50
    error_message = "native.instance_charge_type / system_disk should keep the configured values"
  }

  assert {
    condition     = length(tencentcloud_kubernetes_native_node_pool.full.native[0].subnet_ids) == 2 && tencentcloud_kubernetes_native_node_pool.full.native[0].subnet_ids[0] == "subnet-full0001" && tencentcloud_kubernetes_native_node_pool.full.native[0].security_group_ids[0] == "sg-full0001"
    error_message = "native.subnet_ids / security_group_ids should keep the configured values"
  }

  assert {
    condition     = tencentcloud_kubernetes_native_node_pool.full.native[0].scaling[0].min_replicas == 1 && tencentcloud_kubernetes_native_node_pool.full.native[0].scaling[0].max_replicas == 5 && tencentcloud_kubernetes_native_node_pool.full.native[0].scaling[0].create_policy == "ZonePriority"
    error_message = "native.scaling should match the overridden mock values returned by the cloud"
  }
}

run "create_minimal_native_node_pool" {
  command = apply

  assert {
    condition     = tencentcloud_kubernetes_native_node_pool.minimal.id == "cls-mini0001#np-mini0001"
    error_message = "resource id should be the composite \"<cluster_id>#<node_pool_id>\" returned by CreateNodePool"
  }

  assert {
    condition     = tencentcloud_kubernetes_native_node_pool.minimal.name == "tf-mock-native-pool-mini" && tencentcloud_kubernetes_native_node_pool.minimal.type == "Native"
    error_message = "name / type should keep the configured values"
  }

  assert {
    condition     = length(tencentcloud_kubernetes_native_node_pool.minimal.labels) == 0 && length(tencentcloud_kubernetes_native_node_pool.minimal.taints) == 0 && length(tencentcloud_kubernetes_native_node_pool.minimal.tags) == 0
    error_message = "labels / taints / tags should stay empty for the minimal node pool"
  }

  assert {
    condition     = tencentcloud_kubernetes_native_node_pool.minimal.native[0].instance_charge_type == "POSTPAID_BY_HOUR" && tencentcloud_kubernetes_native_node_pool.minimal.native[0].subnet_ids[0] == "subnet-mini0001" && tencentcloud_kubernetes_native_node_pool.minimal.native[0].instance_types[0] == "S5.LARGE8"
    error_message = "native required fields should keep the configured values"
  }

  assert {
    condition     = tencentcloud_kubernetes_native_node_pool.minimal.native[0].system_disk[0].disk_type == "CLOUD_PREMIUM" && tencentcloud_kubernetes_native_node_pool.minimal.native[0].system_disk[0].disk_size == 100
    error_message = "native.system_disk should keep the configured values"
  }
}

run "create_prepaid_native_node_pool" {
  command = apply

  assert {
    condition     = tencentcloud_kubernetes_native_node_pool.prepaid.id == "cls-prep0001#np-prep0001"
    error_message = "resource id should be the composite \"<cluster_id>#<node_pool_id>\" returned by CreateNodePool"
  }

  assert {
    condition     = tencentcloud_kubernetes_native_node_pool.prepaid.native[0].instance_charge_type == "PREPAID"
    error_message = "native.instance_charge_type should keep the configured PREPAID value"
  }

  assert {
    condition     = tencentcloud_kubernetes_native_node_pool.prepaid.native[0].instance_charge_prepaid[0].period == 12 && tencentcloud_kubernetes_native_node_pool.prepaid.native[0].instance_charge_prepaid[0].renew_flag == "NOTIFY_AND_AUTO_RENEW"
    error_message = "native.instance_charge_prepaid should keep the configured period / renew_flag"
  }

  assert {
    condition     = tencentcloud_kubernetes_native_node_pool.prepaid.native[0].scaling[0].min_replicas == 2 && tencentcloud_kubernetes_native_node_pool.prepaid.native[0].scaling[0].max_replicas == 10 && tencentcloud_kubernetes_native_node_pool.prepaid.native[0].scaling[0].create_policy == "ZoneEquality"
    error_message = "native.scaling should match the overridden mock values returned by the cloud"
  }
}

provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# tencentcloud_tione_training_task
# (CreateTrainingTask + DescribeTrainingTask poll + DeleteTrainingTask,
#  TI-ONE v2021-11-11, managed resource without an update API: every
#  configurable attribute carries a replace modifier.)
#
# Authoritative shape (IACP interface tree + provider schema):
#   name                  string        Required  -> Name
#   charge_type           string        Required  -> ChargeType
#   resource_config_infos set(object)   Required  -> ResourceConfigInfos
#     element: role (string Required), cpu / memory / gpu (int Optional),
#              gpu_type / instance_type / instance_type_alias (string Optional),
#              instance_num (int Optional), rdma_config (object Optional)
#   everything else       Optional      -> eponymous API fields
#   id                    string        Computed  -> CreateTrainingTask response Id
#
# Mock mode never executes Create/Read/Delete (override_resource replaces the
# resource result); the value of these runs is the part Terraform checks
# against the provider schema:
#   * every configuration shape is accepted at plan (no Unsupported argument /
#     Value Conversion Error for the nested sets/objects);
#   * Required arguments validated; Optional arguments may be omitted;
#   * references / outputs resolve.
# ---------------------------------------------------------------------------

# Full configuration exercising every argument group, including the fields
# added by the latest CreateTrainingTask revision (preload_file_source,
# goosefsx_client_cluster_id, ssh_config.user_credential_id_list,
# ssh_config.disable_shared_public_access, expose_port_config.port_elements,
# train_tool_config.enable_profiling).
resource "tencentcloud_tione_training_task" "full" {
  name          = var.task_name
  charge_type   = var.charge_type
  ti_project_id = var.ti_project_id

  resource_config_infos = [
    {
      role          = "WORKER"
      cpu           = 4000
      memory        = 8192
      instance_type = var.instance_type
      instance_num  = 1
    },
  ]

  tags = [
    {
      tag_key   = var.tag_key
      tag_value = var.tag_value
    },
  ]

  image_info = {
    image_type = "CUSTOM"
    image_url  = "tione.tencentcloudcr.com/mock/image:v1"
  }

  code_package_path = {
    bucket = var.bucket
    region = var.region
    paths  = [var.code_path]
  }

  start_cmd_info = {
    start_cmd = var.start_cmd
  }

  data_configs = [
    {
      mapping_path     = var.mapping_path
      data_source_type = "COS"
      cos_source = {
        bucket = var.bucket
        region = var.region
        paths  = [var.code_path]
      }
      preload_file_source = {
        file_id           = "file-mock0001"
        preload_file_type = "PRESET"
      }
      goosefsx_client_cluster_id = "goosefsx-mock0001"
    },
  ]

  output = {
    bucket = var.bucket
    region = var.region
    paths  = [var.output_path]
  }

  schedule_policy = {
    priority_class = "p5"
    back_off_limit = 3
  }

  expose_network_config = {
    ssh_config = {
      enable                       = true
      public_key                   = "ssh-rsa AAAAmock"
      user_credential_id_list      = ["cred-mock0001"]
      disable_shared_public_access = false
    }
    expose_port_config = {
      enable = true
      port_elements = [
        {
          name                = "tensorboard"
          service_listen_port = 6006
          public_visit_port   = 16006
          protocol            = "TCP"
        },
      ]
    }
  }

  train_tool_config = {
    enable_hang_monitor        = true
    hang_monitor_nodes         = ["node-0"]
    log_hang_timeout_in_minute = 30
    enable_profiling           = true
  }

  envs = [
    {
      name  = var.env_name
      value = var.env_value
    },
  ]

  queues = [var.queue_id]
}

# Minimal configuration: only the three Required arguments, every Optional
# argument group omitted.
resource "tencentcloud_tione_training_task" "minimal" {
  name        = "${var.task_name}-minimal"
  charge_type = var.charge_type

  resource_config_infos = [
    {
      role          = "WORKER"
      instance_type = var.instance_type
      instance_num  = 1
    },
  ]
}

output "full_task_id" {
  value = tencentcloud_tione_training_task.full.id
}

output "minimal_task_id" {
  value = tencentcloud_tione_training_task.minimal.id
}

output "full_worker_role" {
  value = [for info in tencentcloud_tione_training_task.full.resource_config_infos : info.role]
}

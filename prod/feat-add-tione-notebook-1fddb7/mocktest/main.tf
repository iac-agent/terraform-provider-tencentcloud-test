provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# tencentcloud_tione_notebook
# (CreateNotebook + DescribeNotebook poll, ModifyNotebook / ModifyNotebookTags,
#  StartNotebook / StopNotebook, DeleteNotebook; TI-ONE v2021-11-11).
#
# Authoritative shape (IACP interface tree + provider schema):
#   Required: name (Name), charge_type (ChargeType),
#             resource_conf (ResourceConf: cpu / memory / gpu / gpu_type /
#             instance_type / spec_template_id, all Optional+Computed),
#             log_enable, root_access, auto_stopping, direct_internet_access
#   Optional: ti_project_id, resource_group_id, vpc_id, subnet_id,
#             volume_source_type, volume_size_in_gb, volume_source_cfs,
#             log_config, lifecycle_script_id, default_code_repo_id,
#             additional_code_repo_ids, automatic_stop_time, tags, data_configs,
#             image_info, image_type, ssh_config, volume_source_goose_fs, envs,
#             expose_port_config, system_disk_config, description,
#             isaac_sim_config, worker_config, resource_supply_attribute, queues,
#             desired_state (Optional+Computed, START / STOP)
#   Computed: id (CreateNotebook response Id), status
#
# Mock mode never executes Create/Read/Update/Delete (override_resource
# replaces the resource result); the value of these runs is the part Terraform
# checks against the provider schema on plan plus reference / output
# resolution on apply.
# ---------------------------------------------------------------------------

# Full configuration exercising every argument group of CreateNotebook,
# including the provider-managed desired_state (START -> StartNotebook).
resource "tencentcloud_tione_notebook" "full" {
  name                   = var.notebook_name
  charge_type            = "POSTPAID_BY_HOUR"
  log_enable             = true
  root_access            = true
  auto_stopping          = true
  direct_internet_access = false
  ti_project_id          = "ti-mock-project-0001"
  description            = "mock notebook with every argument group"

  resource_conf = {
    instance_type = var.instance_type
  }

  image_info = {
    image_type = "PreSet"
    image_url  = "ti-registry.mock/tione/notebook:latest"
  }

  volume_source_type = "CLOUD_PREMIUM"
  volume_size_in_gb  = 50

  log_config = {
    logset_id = "logset-mock0001"
    topic_id  = "topic-mock0001"
  }

  additional_code_repo_ids = ["repo-mock0001"]
  automatic_stop_time      = 8

  tags = [{
    tag_key   = "createdBy"
    tag_value = "terraform"
  }]

  data_configs = [{
    mapping_path      = "/data/mock"
    data_source_type  = "COS"
    data_source_usage = "USER_DATA"
    cos_source = {
      bucket = "mock-bucket-0001"
      region = var.region
      paths  = ["mock/path/"]
    }
    read_only = true
  }]

  ssh_config = {
    enable                       = true
    public_key                   = "ssh-rsa AAAAmock"
    user_credential_id_list      = ["cred-mock0001"]
    disable_shared_public_access = false
  }

  envs = [{
    name  = "MOCK_ENV"
    value = "mock-value"
  }]

  desired_state = "START"

  timeouts {
    create = "10m"
    update = "10m"
    delete = "10m"
  }
}

# Minimal configuration: only the Required arguments, every Optional argument
# omitted.
resource "tencentcloud_tione_notebook" "minimal" {
  name                   = "${var.notebook_name}-minimal"
  charge_type            = "POSTPAID_BY_HOUR"
  log_enable             = false
  root_access            = false
  auto_stopping          = false
  direct_internet_access = false

  resource_conf = {
    instance_type = var.instance_type
  }
}

output "full_notebook_id" {
  value = tencentcloud_tione_notebook.full.id
}

output "minimal_notebook_id" {
  value = tencentcloud_tione_notebook.minimal.id
}

output "full_notebook_name" {
  value = tencentcloud_tione_notebook.full.name
}

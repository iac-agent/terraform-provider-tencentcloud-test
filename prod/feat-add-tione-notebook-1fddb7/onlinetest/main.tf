provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# tencentcloud_tione_notebook — online test (real cloud, no mock)
# (CreateNotebook + DescribeNotebook poll, ModifyNotebook / ModifyNotebookTags,
#  StartNotebook / StopNotebook, DeleteNotebook; TI-ONE v2021-11-11).
#
# Cost / safety shape (lowest-cost form):
#   * charge_type = POSTPAID_BY_HOUR (pay-as-you-go, no monthly subscription);
#   * resource_conf.instance_type = TI.S.LARGE.POST (4C8G, cheapest CPU spec);
#   * volume_source_type = CLOUD_PREMIUM, volume_size_in_gb = 20 (smallest disk);
#   * automatic_stop_time = 1 (auto stop after one hour bounds the bill);
#   * desired_state omitted: the notebook is created in the Stopped state, a
#     stopped notebook is not billed for compute and no StartNotebook is issued;
#   * direct_internet_access = false, no ssh_config, no expose_port_config:
#     nothing is exposed to the public network;
#   * no vpc_id / subnet_id / ti_project_id: the default TI workspace and the
#     cloud-managed default network are used, so no dependency resource is
#     created and no existing resource is referenced;
#   * log_enable = false: no CLS logset / topic is needed;
#   * the notebook is destroyed at the end of every run block (DeleteNotebook),
#     so nothing is left behind.
# ---------------------------------------------------------------------------

resource "tencentcloud_tione_notebook" "this" {
  name                   = var.notebook_name
  charge_type            = "POSTPAID_BY_HOUR"
  description            = var.notebook_description
  log_enable             = false
  root_access            = false
  auto_stopping          = true
  direct_internet_access = false
  volume_source_type     = "CLOUD_PREMIUM"
  volume_size_in_gb      = var.volume_size_in_gb
  automatic_stop_time    = var.automatic_stop_time

  resource_conf = {
    instance_type = var.instance_type
  }

  envs = [{
    name  = var.env_name
    value = var.env_value
  }]

  tags = [{
    tag_key   = var.tag_key
    tag_value = var.tag_value
  }]

  timeouts {
    create = "30m"
    update = "30m"
    delete = "30m"
  }
}

# Cross-check through a different API (DescribeNotebooks, Id filter): the
# notebook must be visible in the list view of the default workspace with the
# same status the resource recorded from DescribeNotebook.
data "tencentcloud_tione_notebooks" "this" {
  filters = [{
    name   = "Id"
    values = [tencentcloud_tione_notebook.this.id]
  }]
}

output "notebook_id" {
  value = tencentcloud_tione_notebook.this.id
}

output "notebook_status" {
  value = tencentcloud_tione_notebook.this.status
}

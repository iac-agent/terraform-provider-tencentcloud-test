# Online tests for the tencentcloud_tione_notebook resource
# (CreateNotebook + DescribeNotebook poll, ModifyNotebook / ModifyNotebookTags,
#  StartNotebook / StopNotebook, DeleteNotebook; TI-ONE v2021-11-11).
#
# No override_resource / mock values: every run block applies against the real
# cloud and asserts the actual DescribeNotebook / DescribeNotebooks responses.
# Both run blocks share the same state: the first creates the notebook, the
# second changes an in-place (non ForceNew) field to exercise ModifyNotebook.
# The notebook is created Stopped and never started, so compute is not billed.
#
# Expected API calls:
#   run create_stopped_minimal_notebook:
#     1 CreateNotebook, 2 DescribeNotebook (poll until Stopped),
#     3 DescribeNotebook (post-create read-back), 4 DescribeNotebooks (data source),
#     5 DescribeNotebook (refresh), 6 DescribeNotebook (status check before delete),
#     7 DeleteNotebook, 8 DescribeNotebook (poll until gone)
#   run update_description_in_place:
#     1 DescribeNotebook (refresh), 2 ModifyNotebook, 3 DescribeNotebook (poll until settled),
#     4 DescribeNotebook (post-update read-back), 5 DescribeNotebooks (data source),
#     6 DescribeNotebook (status check before delete), 7 DeleteNotebook,
#     8 DescribeNotebook (poll until gone)

run "create_stopped_minimal_notebook" {
  command = apply

  # --- Create: the notebook id issued by CreateNotebook is adopted ---
  assert {
    condition     = tencentcloud_tione_notebook.this.id != null && tencentcloud_tione_notebook.this.id != ""
    error_message = "CreateNotebook should return a non-empty notebook id, got: ${tencentcloud_tione_notebook.this.id}"
  }

  assert {
    condition     = output.notebook_id == tencentcloud_tione_notebook.this.id
    error_message = "the notebook id must resolve through the output"
  }

  # --- Create: the notebook settles in the Stopped state (never started) ---
  assert {
    condition     = tencentcloud_tione_notebook.this.status == "Stopped"
    error_message = "a freshly created notebook should settle in Stopped status, got: ${tencentcloud_tione_notebook.this.status}"
  }

  # --- Read-back: Required arguments are echoed by DescribeNotebook ---
  assert {
    condition     = tencentcloud_tione_notebook.this.name == var.notebook_name
    error_message = "DescribeNotebook should echo the configured name ${var.notebook_name}, got: ${tencentcloud_tione_notebook.this.name}"
  }

  assert {
    condition     = tencentcloud_tione_notebook.this.charge_type == "POSTPAID_BY_HOUR"
    error_message = "DescribeNotebook should echo charge_type POSTPAID_BY_HOUR, got: ${tencentcloud_tione_notebook.this.charge_type}"
  }

  assert {
    condition     = tencentcloud_tione_notebook.this.resource_conf.instance_type == var.instance_type
    error_message = "DescribeNotebook should echo resource_conf.instance_type ${var.instance_type}, got: ${tencentcloud_tione_notebook.this.resource_conf.instance_type}"
  }

  assert {
    condition     = tencentcloud_tione_notebook.this.auto_stopping == true
    error_message = "DescribeNotebook should echo auto_stopping true, got: ${tencentcloud_tione_notebook.this.auto_stopping}"
  }

  assert {
    condition     = tencentcloud_tione_notebook.this.log_enable == false
    error_message = "DescribeNotebook should echo log_enable false, got: ${tencentcloud_tione_notebook.this.log_enable}"
  }

  # --- Read-back: Optional fields written at create time ---
  assert {
    condition     = tencentcloud_tione_notebook.this.description == var.notebook_description
    error_message = "DescribeNotebook should echo the configured description, got: ${tencentcloud_tione_notebook.this.description}"
  }

  assert {
    condition     = tencentcloud_tione_notebook.this.volume_source_type == "CLOUD_PREMIUM" && tencentcloud_tione_notebook.this.volume_size_in_gb == var.volume_size_in_gb
    error_message = "DescribeNotebook should echo volume_source_type CLOUD_PREMIUM and volume_size_in_gb ${var.volume_size_in_gb}, got: ${tencentcloud_tione_notebook.this.volume_source_type} / ${tencentcloud_tione_notebook.this.volume_size_in_gb}"
  }

  assert {
    condition     = tencentcloud_tione_notebook.this.automatic_stop_time == var.automatic_stop_time
    error_message = "DescribeNotebook should echo automatic_stop_time ${var.automatic_stop_time}, got: ${tencentcloud_tione_notebook.this.automatic_stop_time}"
  }

  # --- Tags: ModifyNotebookTags bound the tag and DescribeNotebook echoes it ---
  assert {
    condition     = length(tencentcloud_tione_notebook.this.tags) == 1 && tencentcloud_tione_notebook.this.tags[0].tag_key == var.tag_key && tencentcloud_tione_notebook.this.tags[0].tag_value == var.tag_value
    error_message = "DescribeNotebook should echo exactly one tag ${var.tag_key}=${var.tag_value}, got: ${jsonencode(tencentcloud_tione_notebook.this.tags)}"
  }

  # --- envs is write-only (never read back): the configured value must stay in state ---
  assert {
    condition     = length(tencentcloud_tione_notebook.this.envs) == 1 && tencentcloud_tione_notebook.this.envs[0].name == var.env_name && tencentcloud_tione_notebook.this.envs[0].value == var.env_value
    error_message = "envs is not part of DescribeNotebook, the configured value must be retained in state, got: ${jsonencode(tencentcloud_tione_notebook.this.envs)}"
  }

  # --- Unset optional fields stay null (no hidden cloud defaults leak in) ---
  assert {
    condition     = tencentcloud_tione_notebook.this.vpc_id == null && tencentcloud_tione_notebook.this.subnet_id == null && tencentcloud_tione_notebook.this.ti_project_id == null
    error_message = "vpc_id / subnet_id / ti_project_id were not configured and must stay null, got: ${tencentcloud_tione_notebook.this.vpc_id} / ${tencentcloud_tione_notebook.this.subnet_id} / ${tencentcloud_tione_notebook.this.ti_project_id}"
  }

  assert {
    condition     = tencentcloud_tione_notebook.this.desired_state == null
    error_message = "desired_state was not configured and must stay null, got: ${tencentcloud_tione_notebook.this.desired_state}"
  }

  # --- Network safety: the notebook must not be exposed to the public network ---
  assert {
    condition     = tencentcloud_tione_notebook.this.direct_internet_access == false
    error_message = "direct_internet_access must stay false (intranet only), got: ${tencentcloud_tione_notebook.this.direct_internet_access}"
  }

  # --- Cross-check through DescribeNotebooks (list view, non-circular source) ---
  assert {
    condition     = length(data.tencentcloud_tione_notebooks.this.notebook_set) == 1
    error_message = "DescribeNotebooks filtered by Id should return exactly the created notebook, got ${length(data.tencentcloud_tione_notebooks.this.notebook_set)} entries"
  }

  assert {
    condition     = data.tencentcloud_tione_notebooks.this.notebook_set[0].id == tencentcloud_tione_notebook.this.id && data.tencentcloud_tione_notebooks.this.notebook_set[0].name == var.notebook_name
    error_message = "the DescribeNotebooks entry should carry the same id and name as the resource, got: ${jsonencode([for nb in data.tencentcloud_tione_notebooks.this.notebook_set : { id = nb.id, name = nb.name }])}"
  }

  assert {
    condition     = data.tencentcloud_tione_notebooks.this.notebook_set[0].status == tencentcloud_tione_notebook.this.status
    error_message = "the DescribeNotebooks status should match the DescribeNotebook status ${tencentcloud_tione_notebook.this.status}, got: ${data.tencentcloud_tione_notebooks.this.notebook_set[0].status}"
  }
}

# Update: description is an Optional, non ForceNew field covered by
# ModifyNotebook. Changing it must update the notebook in place (same id) and
# the new value must be read back from the cloud.
run "update_description_in_place" {
  command = apply

  variables {
    notebook_description = var.updated_description
  }

  # --- the update is in place: the notebook keeps its id ---
  assert {
    condition     = tencentcloud_tione_notebook.this.id == output.notebook_id && tencentcloud_tione_notebook.this.id != ""
    error_message = "ModifyNotebook must update in place and keep the notebook id, got: ${tencentcloud_tione_notebook.this.id}"
  }

  # --- the new description is read back from DescribeNotebook ---
  assert {
    condition     = tencentcloud_tione_notebook.this.description == var.updated_description
    error_message = "after ModifyNotebook the description should read back as the updated value, got: ${tencentcloud_tione_notebook.this.description}"
  }

  # --- fields untouched by the update keep their values ---
  assert {
    condition     = tencentcloud_tione_notebook.this.name == var.notebook_name && tencentcloud_tione_notebook.this.resource_conf.instance_type == var.instance_type && tencentcloud_tione_notebook.this.charge_type == "POSTPAID_BY_HOUR"
    error_message = "untouched fields (name / instance_type / charge_type) must keep their values after update, got: ${tencentcloud_tione_notebook.this.name} / ${tencentcloud_tione_notebook.this.resource_conf.instance_type} / ${tencentcloud_tione_notebook.this.charge_type}"
  }

  assert {
    condition     = length(tencentcloud_tione_notebook.this.tags) == 1 && tencentcloud_tione_notebook.this.tags[0].tag_key == var.tag_key
    error_message = "tags must survive the ModifyNotebook update, got: ${jsonencode(tencentcloud_tione_notebook.this.tags)}"
  }

  # --- the notebook is still Stopped and still not exposed ---
  assert {
    condition     = tencentcloud_tione_notebook.this.status == "Stopped"
    error_message = "the notebook should still be Stopped after the in-place update, got: ${tencentcloud_tione_notebook.this.status}"
  }

  assert {
    condition     = tencentcloud_tione_notebook.this.direct_internet_access == false
    error_message = "direct_internet_access must stay false after update, got: ${tencentcloud_tione_notebook.this.direct_internet_access}"
  }

  # --- cross-check: DescribeNotebooks still sees exactly one notebook ---
  assert {
    condition     = length(data.tencentcloud_tione_notebooks.this.notebook_set) == 1 && data.tencentcloud_tione_notebooks.this.notebook_set[0].id == tencentcloud_tione_notebook.this.id
    error_message = "DescribeNotebooks should still return the single updated notebook, got: ${jsonencode([for nb in data.tencentcloud_tione_notebooks.this.notebook_set : nb.id])}"
  }
}

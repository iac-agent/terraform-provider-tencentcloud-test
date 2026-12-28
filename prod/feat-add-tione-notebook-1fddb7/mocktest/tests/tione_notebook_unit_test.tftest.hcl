# Mock tests for the tencentcloud_tione_notebook resource
# (CreateNotebook + DescribeNotebook poll, ModifyNotebook,
#  StartNotebook / StopNotebook, DeleteNotebook; TI-ONE v2021-11-11).
#
# Authoritative shape (IACP interface tree + provider schema):
#   * Required: name, charge_type, resource_conf, log_enable, root_access,
#     auto_stopping, direct_internet_access
#   * Optional: every other CreateNotebook request field (ti_project_id,
#     resource_group_id, vpc_id, subnet_id, volume_source_type,
#     volume_size_in_gb, volume_source_cfs, log_config, lifecycle_script_id,
#     default_code_repo_id, additional_code_repo_ids, automatic_stop_time,
#     tags, data_configs, image_info, image_type, ssh_config,
#     volume_source_goose_fs, envs, expose_port_config, system_disk_config,
#     description, isaac_sim_config, worker_config, resource_supply_attribute,
#     queues) plus the provider-managed desired_state (START / STOP)
#   * Computed: id (CreateNotebook response Id), status
#
# Mock mode never executes Create/Read/Update/Delete (override_resource
# replaces the resource result); the value of these runs is the schema
# validation Terraform performs on plan (no Unsupported argument / Value
# Conversion Error for the nested objects and lists) plus reference and
# output resolution on apply.
#
# Missing-Required-argument negative cases are NOT run blocks: Terraform core
# raises "Missing required argument" as a configuration error that aborts a
# run block and cannot be caught by expect_failures. They are executed from
# the CLI with `terraform validate` instead and reported as neg_* results.

override_resource {
  target = tencentcloud_tione_notebook.full
  values = {
    id     = "nb-mock-full-1fddb7"
    status = "Running"
  }
}

override_resource {
  target = tencentcloud_tione_notebook.minimal
  values = {
    id     = "nb-mock-minimal-1fddb7"
    status = "Stopped"
  }
}

# Schema check: the full configuration (every argument group, nested
# objects / lists, timeouts block, desired_state) is accepted at plan and the
# Required arguments are mirrored verbatim.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_tione_notebook.full.name == var.notebook_name && tencentcloud_tione_notebook.full.charge_type == "POSTPAID_BY_HOUR" && tencentcloud_tione_notebook.full.resource_conf.instance_type == var.instance_type
    error_message = "plan must mirror the configured name, charge_type and resource_conf.instance_type"
  }

  assert {
    condition     = tencentcloud_tione_notebook.full.log_enable == true && tencentcloud_tione_notebook.full.root_access == true && tencentcloud_tione_notebook.full.auto_stopping == true && tencentcloud_tione_notebook.full.direct_internet_access == false
    error_message = "the four Required boolean arguments must keep their configured values at plan"
  }

  assert {
    condition     = tencentcloud_tione_notebook.full.desired_state == "START" && tencentcloud_tione_notebook.full.volume_size_in_gb == 50 && length(tencentcloud_tione_notebook.full.data_configs) == 1 && tencentcloud_tione_notebook.full.data_configs[0].cos_source.bucket == "mock-bucket-0001"
    error_message = "desired_state, volume_size_in_gb and the nested data_configs.cos_source must keep their configured values at plan"
  }

  assert {
    condition     = tencentcloud_tione_notebook.full.ssh_config.user_credential_id_list[0] == "cred-mock0001" && tencentcloud_tione_notebook.full.ssh_config.disable_shared_public_access == false && tencentcloud_tione_notebook.full.envs[0].name == "MOCK_ENV"
    error_message = "nested ssh_config / envs values must keep their configured values at plan"
  }
}

# Schema check: the minimal configuration (only the Required arguments) is
# accepted at plan and every omitted Optional argument stays null instead of
# being defaulted by the schema.
run "plan_minimal_optionals_null" {
  command = plan

  assert {
    condition     = tencentcloud_tione_notebook.minimal.image_info == null && tencentcloud_tione_notebook.minimal.log_config == null && tencentcloud_tione_notebook.minimal.volume_source_type == null && tencentcloud_tione_notebook.minimal.ssh_config == null
    error_message = "omitted Optional arguments must stay null at plan"
  }

  assert {
    condition     = tencentcloud_tione_notebook.minimal.queues == null && tencentcloud_tione_notebook.minimal.additional_code_repo_ids == null && tencentcloud_tione_notebook.minimal.envs == null
    error_message = "omitted Optional list arguments must stay null at plan (no hidden defaults)"
  }
}

# Apply + override: the full configuration is accepted end to end and the
# mocked id / status resolve through the resource and the outputs.
run "apply_full_configuration" {
  command = apply

  assert {
    condition     = tencentcloud_tione_notebook.full.id == "nb-mock-full-1fddb7" && output.full_notebook_id == "nb-mock-full-1fddb7"
    error_message = "the mocked notebook id must be adopted into state and exposed via output"
  }

  assert {
    condition     = output.full_notebook_name == var.notebook_name && tencentcloud_tione_notebook.full.name == var.notebook_name
    error_message = "the configured name must be retained in state and resolve via output"
  }
}

# Apply + override: the minimal configuration (Required arguments only) is
# accepted end to end and the mocked id resolves.
run "apply_minimal_configuration" {
  command = apply

  assert {
    condition     = tencentcloud_tione_notebook.minimal.id == "nb-mock-minimal-1fddb7" && output.minimal_notebook_id == "nb-mock-minimal-1fddb7"
    error_message = "the minimal notebook id must be adopted into state and exposed via output"
  }

  assert {
    condition     = tencentcloud_tione_notebook.minimal.name == "${var.notebook_name}-minimal" && tencentcloud_tione_notebook.minimal.resource_conf.instance_type == var.instance_type && tencentcloud_tione_notebook.minimal.log_enable == false
    error_message = "the minimal notebook must retain its configured Required arguments in state after apply"
  }
}

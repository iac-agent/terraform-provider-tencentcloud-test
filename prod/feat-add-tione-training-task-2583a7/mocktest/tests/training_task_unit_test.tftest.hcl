# Mock tests for the tencentcloud_tione_training_task resource
# (CreateTrainingTask + DescribeTrainingTask poll + DeleteTrainingTask,
#  TI-ONE v2021-11-11).
#
# Authoritative shape (IACP interface tree + provider schema):
#   * Required: name, charge_type, resource_config_infos (element: role)
#   * Optional: every other CreateTrainingTask request field, including the
#     fields added by the latest API revision (data_configs.preload_file_source,
#     data_configs.goosefsx_client_cluster_id,
#     expose_network_config.ssh_config.user_credential_id_list,
#     expose_network_config.ssh_config.disable_shared_public_access,
#     expose_network_config.expose_port_config.port_elements,
#     train_tool_config.enable_profiling)
#   * Computed: id (CreateTrainingTask response Id)
#
# Mock mode never executes Create/Read/Delete (override_resource replaces the
# resource result); the value of these runs is the part Terraform checks
# against the provider schema:
#   * full and minimal configurations are accepted at plan;
#   * Optional argument groups may be omitted entirely;
#   * references / outputs resolve.
#
# Missing-Required-argument negative cases are NOT run blocks: Terraform core
# raises "Missing required argument" as a configuration error that aborts a
# run block and cannot be caught by expect_failures. They are executed from
# the CLI with `terraform validate` instead and reported as neg_* results.

override_resource {
  target = tencentcloud_tione_training_task.full
  values = {
    id = "train-mock-full-2583a7"
  }
}

override_resource {
  target = tencentcloud_tione_training_task.minimal
  values = {
    id = "train-mock-minimal-2583a7"
  }
}

# Schema check: the full configuration (every argument group, including the
# newly added API fields) is accepted and the computed id is mocked to a
# known value through apply.
run "apply_full_configuration" {
  command = apply

  assert {
    condition     = tencentcloud_tione_training_task.full.id == "train-mock-full-2583a7"
    error_message = "the mocked task id must be adopted into state"
  }

  assert {
    condition     = output.full_task_id == "train-mock-full-2583a7"
    error_message = "the full_task_id output must resolve to the mocked id"
  }

  assert {
    condition     = length(output.full_worker_role) == 1 && output.full_worker_role[0] == "WORKER"
    error_message = "the resource_config_infos reference must resolve with the configured role"
  }
}

# Schema check: the minimal configuration (only the Required arguments) plans
# and applies, proving every Optional argument group is truly optional.
run "apply_minimal_configuration" {
  command = apply

  assert {
    condition     = tencentcloud_tione_training_task.minimal.id == "train-mock-minimal-2583a7"
    error_message = "the mocked task id must be adopted into state"
  }

  assert {
    condition     = output.minimal_task_id == "train-mock-minimal-2583a7"
    error_message = "the minimal_task_id output must resolve to the mocked id"
  }
}

# Schema check: plan mirrors the configured Required arguments verbatim and
# the omitted Optional arguments stay null (no hidden defaults).
run "plan_full_mirrors_config" {
  command = plan

  assert {
    condition     = tencentcloud_tione_training_task.full.name == var.task_name && tencentcloud_tione_training_task.full.charge_type == var.charge_type
    error_message = "plan must mirror the configured name and charge_type"
  }

  assert {
    condition     = tencentcloud_tione_training_task.full.train_tool_config.enable_profiling == true && tencentcloud_tione_training_task.full.expose_network_config.ssh_config.disable_shared_public_access == false
    error_message = "the newly added API fields must keep their configured values at plan"
  }
}

# Schema check: on the minimal resource every omitted Optional group stays
# null instead of being defaulted by the schema.
run "plan_minimal_keeps_optionals_null" {
  command = plan

  assert {
    condition     = tencentcloud_tione_training_task.minimal.image_info == null && tencentcloud_tione_training_task.minimal.train_tool_config == null && tencentcloud_tione_training_task.minimal.expose_network_config == null
    error_message = "omitted Optional argument groups must stay null"
  }
}

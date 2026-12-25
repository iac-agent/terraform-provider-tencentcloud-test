# Schema-plan tests for tencentcloud_cynosdb_readonly_instance.
#
# Authoritative schema (this resource version):
#   Required: cluster_id (ForceNew), instance_name (ForceNew, changed field wired
#             to AddInstances.InstanceName);
#   Optional: force_delete (default false), instance_cpu_core,
#             instance_memory_size, instance_maintain_weekdays,
#             instance_maintain_start_time, instance_maintain_duration;
#   Optional+Computed: vpc_id, subnet_id;
#   Computed: instance_id, instance_status, instance_storage_size.
#
# Plan runs exercise provider schema validation directly (no cloud API call, no
# override_resource in this file).
#
# Negative cases (neg_cluster_id / neg_instance_name missing Required arguments)
# are verified from the command line via negatives/ + run_negatives.sh, because
# Terraform core configuration errors cannot be captured by expect_failures.

run "full_config_plan" {
  command = plan

  assert {
    condition     = tencentcloud_cynosdb_readonly_instance.full.instance_name == "tf-mock-readonly-full" && tencentcloud_cynosdb_readonly_instance.full.cluster_id == "cynosdbmysql-mockcluster01"
    error_message = "Required arguments instance_name / cluster_id should keep configured values in plan"
  }

  assert {
    condition     = tencentcloud_cynosdb_readonly_instance.full.instance_cpu_core == 2 && tencentcloud_cynosdb_readonly_instance.full.instance_memory_size == 4 && tencentcloud_cynosdb_readonly_instance.full.force_delete == true
    error_message = "Optional arguments instance_cpu_core / instance_memory_size / force_delete should be accepted and keep configured values"
  }

  assert {
    condition     = output.full_instance_name == "tf-mock-readonly-full"
    error_message = "output referencing the new instance_name field should resolve during plan"
  }
}

run "minimal_config_plan" {
  command = plan

  assert {
    condition     = tencentcloud_cynosdb_readonly_instance.minimal.instance_name == "tf-mock-readonly-minimal" && tencentcloud_cynosdb_readonly_instance.minimal.cluster_id == "cynosdbmysql-mockcluster02"
    error_message = "Required arguments instance_name / cluster_id should be accepted with all Optional arguments omitted"
  }

  assert {
    condition     = tencentcloud_cynosdb_readonly_instance.minimal.instance_cpu_core == null && tencentcloud_cynosdb_readonly_instance.minimal.instance_memory_size == null
    error_message = "omitted Optional instance_cpu_core / instance_memory_size (no schema Default) should plan as null"
  }

  assert {
    condition     = output.minimal_instance_name == "tf-mock-readonly-minimal"
    error_message = "output referencing the new instance_name field should resolve for the minimal config"
  }
}

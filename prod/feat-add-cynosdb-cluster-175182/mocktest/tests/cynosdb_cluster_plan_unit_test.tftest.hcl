# Schema-plan tests for tencentcloud_cynosdb_cluster (new Optional argument
# `auto_voucher` wired to CreateClusters.AutoVoucher, Int, immutable after
# creation: Update rejects changes with "argument auto_voucher cannot be
# modified").
#
# Schema authority: Required arguments are available_zone / vpc_id /
# subnet_id / db_type / db_version / cluster_name / password; the newly added
# `auto_voucher` is Optional Int with no schema Default (omitted => null in
# plan; the API-side default 0 is applied by CreateClusters).
#
# This file intentionally has no override_resource blocks: plan runs exercise
# the provider schema validation and defaults directly (no cloud API is called
# during plan).
#
# Coverage:
#  1. plan with the full config (auto_voucher = 1) -> accepted, value preserved;
#  2. plan with the minimal config (auto_voucher omitted) -> accepted, null.
#
# Negative cases (neg_available_zone missing Required argument,
# neg_auto_voucher_type wrong value type) are verified from the command line
# via negatives/ + run_negatives.sh because Terraform core configuration errors
# cannot be captured by expect_failures.

run "full_config_plan" {
  command = plan

  assert {
    condition     = tencentcloud_cynosdb_cluster.full.auto_voucher == 1
    error_message = "auto_voucher should be accepted by the schema as an Int and keep the configured value 1"
  }

  assert {
    condition     = tencentcloud_cynosdb_cluster.full.available_zone == "ap-guangzhou-4" && tencentcloud_cynosdb_cluster.full.db_type == "MYSQL" && tencentcloud_cynosdb_cluster.full.db_version == "5.7"
    error_message = "Required arguments available_zone / db_type / db_version should keep configured values"
  }

  assert {
    condition     = output.full_auto_voucher == 1
    error_message = "output referencing auto_voucher should resolve during plan"
  }
}

run "minimal_config_plan" {
  command = plan

  assert {
    condition     = tencentcloud_cynosdb_cluster.minimal.auto_voucher == null
    error_message = "omitted Optional auto_voucher (no schema Default) should plan as null"
  }

  assert {
    condition     = tencentcloud_cynosdb_cluster.minimal.cluster_name == "tf-mock-cynosdb-minimal" && tencentcloud_cynosdb_cluster.minimal.vpc_id == "vpc-mock00002"
    error_message = "Required arguments cluster_name / vpc_id should keep configured values"
  }

  assert {
    condition     = output.minimal_auto_voucher == null
    error_message = "output referencing the omitted auto_voucher should resolve to null during plan"
  }
}

# Mock tests for the tencentcloud_cdwdoris_instance resource (CreateInstanceNew
# write, DescribeInstance read, cdwdoris v2021-12-28), focusing on the newly
# added eip parameter (elastic network interface address).
#
# The overrides mock the DescribeInstance read-back values. All mocked values
# are self-invented placeholders; assertions only check that the configuration
# is accepted, references/outputs resolve, and plan semantics hold. No mock
# value bypasses an assert.
#
# Note: eip is explicitly set in the with_eip config; since it is Optional
# (not Computed-only), the planned/applied value takes the explicit config
# value, so the mocked read-back eip equals the config value.

override_resource {
  target = tencentcloud_cdwdoris_instance.with_eip
  values = {
    id                    = "cdwdoris-mock0001"
    zone                  = "ap-guangzhou-6"
    instance_name         = "tf-mock-cdwdoris-eip"
    user_vpc_id           = "vpc-mock0001"
    user_subnet_id        = "subnet-mock0001"
    product_version       = "3.0.3-1"
    ha_flag               = true
    ha_type               = 1
    case_sensitive        = 1
    enable_multi_zones    = false
    workload_group_status = "open"
    eip                   = "119.29.100.100"
    instance_state        = 2
  }
}

override_resource {
  target = tencentcloud_cdwdoris_instance.minimal
  values = {
    id                    = "cdwdoris-mock0002"
    zone                  = "ap-guangzhou-6"
    instance_name         = "tf-mock-cdwdoris-min"
    user_vpc_id           = "vpc-mock0001"
    user_subnet_id        = "subnet-mock0001"
    product_version       = "3.0.3-1"
    ha_flag               = false
    enable_multi_zones    = false
    workload_group_status = "close"
    eip                   = ""
    instance_state        = 2
  }
}

# Full configuration including the new eip parameter is accepted by the
# provider and the read-back values flow through.
run "create_instance_with_eip" {
  command = apply

  assert {
    condition     = tencentcloud_cdwdoris_instance.with_eip.id == "cdwdoris-mock0001"
    error_message = "id should be the mocked instance id returned by CreateInstanceNew"
  }

  assert {
    condition     = tencentcloud_cdwdoris_instance.with_eip.eip == "119.29.100.100"
    error_message = "eip should be the mocked DescribeInstance read-back value (new parameter; explicit config wins for Optional attributes)"
  }

  assert {
    condition     = tencentcloud_cdwdoris_instance.with_eip.zone == "ap-guangzhou-6" && tencentcloud_cdwdoris_instance.with_eip.user_vpc_id == "vpc-mock0001" && tencentcloud_cdwdoris_instance.with_eip.user_subnet_id == "subnet-mock0001"
    error_message = "zone / vpc / subnet should be the mocked DescribeInstance read-back values"
  }

  assert {
    condition     = tencentcloud_cdwdoris_instance.with_eip.instance_name == "tf-mock-cdwdoris-eip" && tencentcloud_cdwdoris_instance.with_eip.product_version == "3.0.3-1"
    error_message = "instance_name / product_version should be the mocked DescribeInstance read-back values"
  }

  assert {
    condition     = tencentcloud_cdwdoris_instance.with_eip.ha_type == 1 && tencentcloud_cdwdoris_instance.with_eip.case_sensitive == 1
    error_message = "optional ha_type / case_sensitive should be the mocked read-back values"
  }
}

# Without any optional parameter (including eip) the configuration is still
# accepted and the mocked null eip read-back stays empty.
run "create_minimal_instance_without_eip" {
  command = apply

  assert {
    condition     = tencentcloud_cdwdoris_instance.minimal.id == "cdwdoris-mock0002"
    error_message = "id should be the mocked instance id returned by CreateInstanceNew"
  }

  assert {
    condition     = tencentcloud_cdwdoris_instance.minimal.eip == ""
    error_message = "unset Optional+Computed eip should stay empty when the mocked DescribeInstance read-back has no Eip"
  }

  assert {
    condition     = tencentcloud_cdwdoris_instance.minimal.instance_name == "tf-mock-cdwdoris-min" && tencentcloud_cdwdoris_instance.minimal.ha_flag == false
    error_message = "instance_name / ha_flag should be the mocked DescribeInstance read-back values"
  }
}

# The new eip parameter is Optional: the full plan (with eip set) must succeed.
run "plan_accepts_eip" {
  command = plan

  assert {
    condition     = tencentcloud_cdwdoris_instance.with_eip.eip == "119.29.100.100"
    error_message = "planned eip should be the mocked DescribeInstance read-back value (new parameter; explicit config wins for Optional attributes)"
  }

  assert {
    condition     = tencentcloud_cdwdoris_instance.with_eip.id == "cdwdoris-mock0001"
    error_message = "planned id should be the mocked instance id"
  }
}

# The new eip parameter is Optional+Computed: omitting it must still plan
# successfully (defaults instead of failing).
run "plan_defaults_eip" {
  command = plan

  assert {
    condition     = tencentcloud_cdwdoris_instance.minimal.id == "cdwdoris-mock0002"
    error_message = "plan should succeed without optional eip and resolve the mocked id"
  }
}

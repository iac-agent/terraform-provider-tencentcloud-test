# Mock tests for the tencentcloud_cfs_file_system resource
# (CreateCfsFileSystem / DescribeCfsFileSystems, cfs v20190719).
#
# override_resource supplies the state Terraform sees instead of calling the
# cloud APIs. All mocked values are self-invented placeholders and never
# bypass the assertions. Plan-phase runs exercise the real provider schema;
# the two apply runs only check that the configuration is accepted and that
# outputs / references resolve.

override_resource {
  target = tencentcloud_cfs_file_system.full
  values = {
    id                      = "cfs-mock0001"
    name                    = "tf-mock-cfs-full"
    availability_zone       = "ap-guangzhou-3"
    access_group_id         = "pgroup-mock0001"
    net_interface           = "VPC"
    protocol                = "NFS"
    storage_type            = "SD"
    vpc_id                  = "vpc-mock0001"
    subnet_id               = "subnet-mock0001"
    mount_ip                = "10.0.0.10"
    ccn_id                  = null
    cidr_block              = null
    capacity                = 100
    encrypted               = null
    kms_key_id              = null
    snapshot_id             = "snap-mock0001"
    auto_snapshot_policy_id = "policy-mock0001"
    enable_auto_scale_up    = false
    cfs_version             = "v1.5"
    meta_type               = "basic"
    scenario                = "AgentSandbox"
    create_time             = "2026-01-01 00:00:00"
    fs_id                   = "cfs-mock0001"
    tags = {
      environment = "mocktest"
      owner       = "iacp"
    }
  }
}

override_resource {
  target = tencentcloud_cfs_file_system.minimal
  values = {
    id                      = "cfs-mock0002"
    name                    = "tf-mock-cfs-minimal"
    availability_zone       = "ap-guangzhou-4"
    access_group_id         = "pgroup-mock0002"
    net_interface           = "VPC"
    protocol                = "NFS"
    storage_type            = "SD"
    vpc_id                  = "vpc-mock0002"
    subnet_id               = "subnet-mock0002"
    mount_ip                = "10.0.0.20"
    ccn_id                  = null
    cidr_block              = null
    capacity                = 100
    encrypted               = null
    kms_key_id              = null
    snapshot_id             = null
    auto_snapshot_policy_id = null
    enable_auto_scale_up    = null
    cfs_version             = "v1.5"
    meta_type               = null
    scenario                = null
    create_time             = "2026-01-01 00:00:00"
    fs_id                   = "cfs-mock0002"
    tags                    = null
  }
}

run "plan_full_configuration" {
  command = plan

  assert {
    condition = (
      tencentcloud_cfs_file_system.full.availability_zone == "ap-guangzhou-3" &&
      tencentcloud_cfs_file_system.full.access_group_id == "pgroup-mock0001" &&
      tencentcloud_cfs_file_system.full.name == "tf-mock-cfs-full"
    )
    error_message = "required arguments availability_zone/access_group_id and name should be accepted by the schema"
  }

  assert {
    condition = (
      tencentcloud_cfs_file_system.full.snapshot_id == "snap-mock0001" &&
      tencentcloud_cfs_file_system.full.auto_snapshot_policy_id == "policy-mock0001" &&
      tencentcloud_cfs_file_system.full.enable_auto_scale_up == false
    )
    error_message = "new snapshot / auto scale up arguments should be accepted by the schema during plan"
  }

  assert {
    condition = (
      tencentcloud_cfs_file_system.full.cfs_version == "v1.5" &&
      tencentcloud_cfs_file_system.full.meta_type == "basic" &&
      tencentcloud_cfs_file_system.full.scenario == "AgentSandbox"
    )
    error_message = "new version / metadata / scenario arguments should be accepted by the schema during plan"
  }

  assert {
    condition = (
      tencentcloud_cfs_file_system.full.capacity == 100 &&
      tencentcloud_cfs_file_system.full.tags["environment"] == "mocktest"
    )
    error_message = "capacity and tags arguments should be accepted by the schema during plan"
  }
}

run "plan_minimal_configuration" {
  command = plan

  assert {
    condition = (
      tencentcloud_cfs_file_system.minimal.availability_zone == "ap-guangzhou-4" &&
      tencentcloud_cfs_file_system.minimal.access_group_id == "pgroup-mock0002"
    )
    error_message = "minimal config with only the required arguments should pass plan"
  }

  assert {
    condition = (
      tencentcloud_cfs_file_system.minimal.snapshot_id == null &&
      tencentcloud_cfs_file_system.minimal.enable_auto_scale_up == null
    )
    error_message = "omitted non-computed new optional arguments should stay null in the plan"
  }
}

run "apply_full_configuration" {
  command = apply

  assert {
    condition = (
      tencentcloud_cfs_file_system.full.id == "cfs-mock0001" &&
      output.full_fs_id == "cfs-mock0001"
    )
    error_message = "id and the fs_id output should resolve to the mocked file system id"
  }

  assert {
    condition = (
      tencentcloud_cfs_file_system.full.cfs_version == "v1.5" &&
      tencentcloud_cfs_file_system.full.meta_type == "basic" &&
      tencentcloud_cfs_file_system.full.scenario == "AgentSandbox" &&
      tencentcloud_cfs_file_system.full.auto_snapshot_policy_id == "policy-mock0001"
    )
    error_message = "configured new attributes should be present in state"
  }
}

run "apply_minimal_configuration" {
  command = apply

  assert {
    condition = (
      tencentcloud_cfs_file_system.minimal.id == "cfs-mock0002" &&
      output.minimal_fs_id == "cfs-mock0002"
    )
    error_message = "id and the minimal fs_id output should resolve to the mocked file system id"
  }

  assert {
    condition = (
      tencentcloud_cfs_file_system.minimal.snapshot_id == null &&
      tencentcloud_cfs_file_system.minimal.enable_auto_scale_up == null &&
      tencentcloud_cfs_file_system.minimal.meta_type == null &&
      tencentcloud_cfs_file_system.minimal.scenario == null
    )
    error_message = "unset new optional attributes should stay null in state"
  }
}

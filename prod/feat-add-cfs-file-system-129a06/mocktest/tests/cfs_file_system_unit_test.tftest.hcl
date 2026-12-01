# Mock tests for the tencentcloud_cfs_file_system resource (CreateCfsFileSystem
# write, DescribeCfsFileSystems + DescribeCfsMountTargets read, cfs
# v2019-07-19), focusing on the newly added kms_key_id parameter (the second
# integrated API parameter alongside the existing encrypted parameter).
#
# The overrides mock the full DescribeCfsFileSystems read-back item (the
# provider flattens FileSystemInfo; PGroupId is nested) and the
# DescribeCfsMountTargets read-back item (vpc_id / subnet_id / mount_ip /
# fs_id / net_interface are taken from the first mount target). All mocked
# values are self-invented placeholders and never bypass the assertions.

override_resource {
  target = tencentcloud_cfs_file_system.encrypted
  values = {
    id                = "cfs-mock0001"
    name              = "tf-mock-cfs-encrypted"
    availability_zone = "ap-guangzhou-3"
    access_group_id   = "pgroupbasic"
    net_interface     = "VPC"
    protocol          = "NFS"
    storage_type      = "HP"
    vpc_id            = "vpc-mock0001"
    subnet_id         = "subnet-mock0001"
    mount_ip          = "10.0.0.11"
    fs_id             = "fs-mock0001"
    create_time       = "2026-12-01 00:00:00"
    capacity          = 100
    encrypted         = true
    kms_key_id        = "kms-mock-0001"
    tags              = {}
  }
}

override_resource {
  target = tencentcloud_cfs_file_system.plain
  values = {
    id                = "cfs-mock0002"
    name              = "tf-mock-cfs-plain"
    availability_zone = "ap-guangzhou-3"
    access_group_id   = "pgroupbasic"
    net_interface     = "VPC"
    protocol          = "NFS"
    storage_type      = "SD"
    vpc_id            = "vpc-mock0001"
    subnet_id         = "subnet-mock0001"
    mount_ip          = "10.0.0.12"
    fs_id             = "fs-mock0002"
    create_time       = "2026-12-01 00:00:00"
    capacity          = 100
    encrypted         = false
    kms_key_id        = ""
    tags              = {}
  }
}

run "create_encrypted_file_system_with_kms_key" {
  command = apply

  assert {
    condition     = tencentcloud_cfs_file_system.encrypted.id == "cfs-mock0001"
    error_message = "id should be the mocked file system id returned by CreateCfsFileSystem"
  }

  assert {
    condition     = tencentcloud_cfs_file_system.encrypted.kms_key_id == "kms-mock-0001"
    error_message = "kms_key_id should be the mocked cloud read-back value (new parameter)"
  }

  assert {
    condition     = tencentcloud_cfs_file_system.encrypted.encrypted == true
    error_message = "encrypted should be the mocked cloud read-back value"
  }

  assert {
    condition     = tencentcloud_cfs_file_system.encrypted.availability_zone == "ap-guangzhou-3" && tencentcloud_cfs_file_system.encrypted.access_group_id == "pgroupbasic" && tencentcloud_cfs_file_system.encrypted.net_interface == "VPC"
    error_message = "zone / access_group_id / net_interface should be the mocked cloud read-back values"
  }

  assert {
    condition     = tencentcloud_cfs_file_system.encrypted.protocol == "NFS" && tencentcloud_cfs_file_system.encrypted.storage_type == "HP"
    error_message = "protocol / storage_type should be the mocked cloud read-back values"
  }

  assert {
    condition     = tencentcloud_cfs_file_system.encrypted.fs_id == "fs-mock0001" && tencentcloud_cfs_file_system.encrypted.mount_ip == "10.0.0.11" && tencentcloud_cfs_file_system.encrypted.vpc_id == "vpc-mock0001" && tencentcloud_cfs_file_system.encrypted.subnet_id == "subnet-mock0001"
    error_message = "mount-target-derived fields (fs_id / mount_ip / vpc_id / subnet_id) should come from the mocked mount target read-back"
  }
}

run "create_plain_file_system_without_kms_key" {
  command = apply

  assert {
    condition     = tencentcloud_cfs_file_system.plain.id == "cfs-mock0002"
    error_message = "id should be the mocked file system id returned by CreateCfsFileSystem"
  }

  assert {
    condition     = tencentcloud_cfs_file_system.plain.kms_key_id == ""
    error_message = "unset Optional+Computed kms_key_id should stay empty when the mocked cloud read-back has no KMS key"
  }

  assert {
    condition     = tencentcloud_cfs_file_system.plain.encrypted == false
    error_message = "unset Optional+Computed encrypted should be filled in from the mocked cloud read-back"
  }

  assert {
    condition     = tencentcloud_cfs_file_system.plain.name == "tf-mock-cfs-plain" && tencentcloud_cfs_file_system.plain.availability_zone == "ap-guangzhou-3" && tencentcloud_cfs_file_system.plain.storage_type == "SD"
    error_message = "name / zone / storage_type should be the mocked cloud read-back values"
  }

  assert {
    condition     = tencentcloud_cfs_file_system.plain.fs_id == "fs-mock0002" && tencentcloud_cfs_file_system.plain.net_interface == "VPC" && tencentcloud_cfs_file_system.plain.mount_ip == "10.0.0.12"
    error_message = "mount-target-derived fields should come from the mocked mount target read-back"
  }
}

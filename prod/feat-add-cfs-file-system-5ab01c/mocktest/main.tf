provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# CFS file system with the full optional configuration exposed by
# CreateCfsFileSystem (including the newly added snapshot / version / metadata
# parameters). Mock tests never call the real cloud API.
resource "tencentcloud_cfs_file_system" "full" {
  name              = "tf-mock-cfs-full"
  availability_zone = "ap-guangzhou-3"
  access_group_id   = "pgroup-mock0001"
  net_interface     = "VPC"
  protocol          = "NFS"
  storage_type      = "SD"
  vpc_id            = "vpc-mock0001"
  subnet_id         = "subnet-mock0001"
  mount_ip          = "10.0.0.10"
  capacity          = 100

  snapshot_id              = "snap-mock0001"
  auto_snapshot_policy_id  = "policy-mock0001"
  enable_auto_scale_up     = false
  cfs_version              = "v1.5"
  meta_type                = "basic"
  scenario                 = "AgentSandbox"

  tags = {
    environment = "mocktest"
    owner       = "iacp"
  }
}

# Minimal CFS file system: only the required create arguments
# (availability_zone and access_group_id) are set; all optional fields,
# including the newly added ones, stay omitted.
resource "tencentcloud_cfs_file_system" "minimal" {
  availability_zone = "ap-guangzhou-4"
  access_group_id   = "pgroup-mock0002"
}

output "full_fs_id" {
  value = tencentcloud_cfs_file_system.full.fs_id
}

output "minimal_fs_id" {
  value = tencentcloud_cfs_file_system.minimal.id
}

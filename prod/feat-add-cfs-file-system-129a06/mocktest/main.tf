provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# A standard VPC NFS file system created with the newly added kms_key_id
# parameter (encryption whitelisted in the region). Create calls
# CreateCfsFileSystem, read calls DescribeCfsFileSystems +
# DescribeCfsMountTargets + tag APIs.
resource "tencentcloud_cfs_file_system" "encrypted" {
  name              = "tf-mock-cfs-encrypted"
  availability_zone = "ap-guangzhou-3"
  access_group_id   = "pgroupbasic"
  net_interface     = "VPC"
  protocol          = "NFS"
  storage_type      = "HP"
  vpc_id            = "vpc-mock0001"
  subnet_id         = "subnet-mock0001"
  encrypted         = true
  kms_key_id        = "kms-mock-0001"
}

# A file system created without the new parameters; the unset
# Optional+Computed kms_key_id (and other read-back fields) are filled in
# from the mocked cloud read-back.
resource "tencentcloud_cfs_file_system" "plain" {
  name              = "tf-mock-cfs-plain"
  availability_zone = "ap-guangzhou-3"
  access_group_id   = "pgroupbasic"
  net_interface     = "VPC"
  protocol          = "NFS"
  storage_type      = "SD"
  vpc_id            = "vpc-mock0001"
  subnet_id         = "subnet-mock0001"
}

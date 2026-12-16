provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `access_group_id` is a Required argument of
# tencentcloud_cfs_file_system (CreateCfsFileSystem.PGroupId, Required).
resource "tencentcloud_cfs_file_system" "neg_access_group_id" {
  availability_zone = "ap-guangzhou-3"
  # access_group_id intentionally omitted.
}

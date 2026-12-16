provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `availability_zone` is a Required argument of
# tencentcloud_cfs_file_system (CreateCfsFileSystem.Zone, Required).
resource "tencentcloud_cfs_file_system" "neg_availability_zone" {
  # availability_zone intentionally omitted.
  access_group_id = "pgroup-neg0001"
}

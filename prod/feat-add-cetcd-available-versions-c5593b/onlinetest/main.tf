provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for the tencentcloud_cetcd_available_versions data source
# (DescribeEtcdAvailableVersions, cetcd v2022-03-25).
#
# DescribeEtcdAvailableVersions is a read-only query with no request parameters
# and no cloud-side side effects, so no resources are created or destroyed; the
# test only applies the data block and asserts against real cloud responses.
data "tencentcloud_cetcd_available_versions" "all" {}

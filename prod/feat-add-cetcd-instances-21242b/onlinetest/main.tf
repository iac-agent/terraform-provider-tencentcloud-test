provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online tests for the tencentcloud_cetcd_instances data source
# (DescribeEtcdInstances, cetcd v2022-03-25).
#
# DescribeEtcdInstances is a pure read-only list query, so nothing is created
# or destroyed here: `terraform test` leaves no cloud-side residue. The
# provider pages through the result set internally (Limit fixed at 50), so a
# single data source read returns the complete list of matching instances.
#
# The account may hold zero or more etcd instances, therefore the filtered
# queries derive their filter values from the unfiltered query ("all"), with a
# syntactically valid placeholder fallback:
#   - account has instances  -> filtered reads are cross-checked against the
#                               unfiltered list (non-circular validation);
#   - account has no instance -> every read must return an empty list (never
#                               null / never an error) for the placeholder.

data "tencentcloud_cetcd_instances" "all" {}

# Second independent read of the same query, used by the repeatability case.
data "tencentcloud_cetcd_instances" "all_again" {}

locals {
  first_etcd = try(data.tencentcloud_cetcd_instances.all.etcds[0], null)

  # Real values taken from the unfiltered read when available, empty string
  # otherwise (null / missing attribute / empty list all collapse to "").
  first_instance_id = coalesce(try(local.first_etcd.instance_id, null), "")
  first_vpc_id      = coalesce(try(local.first_etcd.vpc_id, null), "")

  # Placeholder ids match nothing on the cloud side (returned list must be empty).
  sample_instance_id = local.first_instance_id != "" ? local.first_instance_id : "etcd-00000000"
  sample_vpc_id      = local.first_vpc_id != "" ? local.first_vpc_id : "vpc-00000000"
}

# Query by instance_ids (mutually exclusive with filters).
data "tencentcloud_cetcd_instances" "by_instance_ids" {
  instance_ids = [local.sample_instance_id]
}

# Query with a filters entry on name = "instance-id".
data "tencentcloud_cetcd_instances" "by_instance_id_filter" {
  filters = [
    {
      name   = "instance-id"
      values = [local.sample_instance_id]
    },
  ]
}

# Query with a filters entry on name = "vpc-id".
data "tencentcloud_cetcd_instances" "by_vpc_id_filter" {
  filters = [
    {
      name   = "vpc-id"
      values = [local.sample_vpc_id]
    },
  ]
}

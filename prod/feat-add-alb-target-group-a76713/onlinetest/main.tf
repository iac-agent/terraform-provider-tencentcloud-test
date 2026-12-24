provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Fixed unique suffix (last 6 chars of the task id) so the objects created
  # by this test can never collide with existing resources in the account.
  name_prefix = "ai-online-p0y9tq"

  # The VPC the target group lives in: an existing vpc_id filled in the
  # 执行前置 step, or the dedicated VPC self-created below.
  target_group_vpc_id = var.vpc_id != "" ? var.vpc_id : tencentcloud_vpc.this[0].id
}

# VPC dependency (free of charge): self-created unless the user filled an
# existing vpc_id. `terraform test` destroys it at the end of the run together
# with the managed target group; nothing is left behind and no existing
# resource is referenced.
resource "tencentcloud_vpc" "this" {
  count = var.vpc_id == "" ? 1 : 0

  name       = "${local.name_prefix}-vpc"
  cidr_block = "10.99.0.0/16"
}

# tencentcloud_alb_target_group (alb v20251030):
#   Create  -> CreateTargetGroup (+ DescribeAsyncJobs polling, + read back)
#   Read    -> DescribeTargetGroups
#   Update  -> ModifyTargetGroupAttributes (+ DescribeAsyncJobs polling, + read back)
#   Delete  -> DeleteTargetGroups (+ DescribeAsyncJobs polling)
#
# The provider validator requires health_check_config to be set explicitly
# (an omitted block leaves the cloud default in charge, which enables health
# checks with no health_check_host and is rejected asynchronously AFTER the
# target group is created), so the block is always present here. Only the
# required arguments plus the fields under test are set: protocol,
# keepalive_enabled and the other Optional+Computed leaves stay unset at create
# to verify the cloud defaults in the read-back.
resource "tencentcloud_alb_target_group" "example" {
  target_type = var.target_type
  vpc_id      = local.target_group_vpc_id

  target_group_name   = var.target_group_name
  scheduler_algorithm = var.scheduler_algorithm

  health_check_config = {
    health_check_enabled  = var.health_check_enabled
    health_check_protocol = var.health_check_protocol
  }

  sticky_session_config = {
    sticky_session_enabled = var.sticky_session_enabled
  }

  tags = [
    {
      tag_key   = "createdBy"
      tag_value = "tf-agentflow"
    }
  ]
}

output "target_group_id" {
  description = "The created ALB target group id (lbtg-xxxxxxxx)."
  value       = tencentcloud_alb_target_group.example.id
}

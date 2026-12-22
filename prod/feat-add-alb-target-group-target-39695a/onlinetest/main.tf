provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Primary intranet IPv4 of the ENI given as the dependency input: this is the
  # address the backend target registers into the ALB target group with. The
  # HCL conditional is lazy, so the lookup only runs when eni_id is provided.
  eni_primary_ip = var.eni_id != "" ? (
    [for ip in data.tencentcloud_enis.this[0].enis[0].ipv4s : ip.ip if ip.primary][0]
  ) : ""
}

# The backend IP of an Instance-type ALB target group must be a real ENI
# intranet IP inside the target group's VPC, so it is taken from an existing
# ENI (filled in the 执行前置 step) instead of being invented; nothing is
# created besides the managed target itself, and `terraform test` removes the
# target at the end of the run (the target group and the ENI are untouched).
data "tencentcloud_enis" "this" {
  count = var.eni_id != "" ? 1 : 0

  ids = [var.eni_id]
}

# tencentcloud_alb_target_group_target (alb v20251030):
#   Create  -> AddTargetsToTargetGroup (+ DescribeAsyncJobs polling)
#   Read    -> DescribeTargetGroupTargets
#   Update  -> ModifyTargetsInTargetGroup (weight only; the other fields are
#             RequiresReplace)
#   Delete  -> RemoveTargetsFromTargetGroup (+ DescribeAsyncJobs polling)
resource "tencentcloud_alb_target_group_target" "example" {
  target_group_id = var.target_group_id
  target_ip       = local.eni_primary_ip
  port            = var.port
  weight          = var.weight

  lifecycle {
    precondition {
      condition     = var.target_group_id != ""
      error_message = "target_group_id must be provided: an existing ALB target group id (lbtg-xxxxxxxx, created in the ALB console or via the CreateTargetGroup API)."
    }

    precondition {
      condition     = var.eni_id != ""
      error_message = "eni_id must be provided: an existing ENI in the same VPC as target_group_id; its primary intranet IP is registered as the backend target."
    }
  }
}

output "target_group_target_id" {
  value = tencentcloud_alb_target_group_target.example.id
}

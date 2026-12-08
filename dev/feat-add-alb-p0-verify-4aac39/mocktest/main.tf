provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_alb_p0_verify is the read-only data source for
# DescribeTargetGroupTargets (ALB v2025-10-30): it returns the backend
# services (targets) of an existing target group.
data "tencentcloud_alb_p0_verify" "instance" {
  target_group_id = "lbtg-8p2k9x1m"
}

# Second instance using the optional filters block (Name=TargetIp), to cover
# the nested query-input mapping independently of the first instance.
data "tencentcloud_alb_p0_verify" "ip_filtered" {
  target_group_id = "lbtg-3f7d5n2q"

  filters = [
    {
      name   = "TargetIp"
      values = ["10.0.1.15", "10.0.1.16"]
    }
  ]
}

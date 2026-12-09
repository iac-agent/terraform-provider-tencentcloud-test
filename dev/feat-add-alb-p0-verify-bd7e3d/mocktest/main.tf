provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_alb_p0_verify maps DescribeTargetGroupTargets (ALB v2025-10-30,
# read-only): it returns the backend services (targets) of an existing target
# group. Required query input: target_group_id. Optional: filters.
data "tencentcloud_alb_p0_verify" "instance" {
  target_group_id = "lbtg-8p2k9x1m"
}

# Second instance exercising the optional filters block (Name=TargetIp) so the
# nested name/values query-input mapping is covered on its own.
data "tencentcloud_alb_p0_verify" "ip_filtered" {
  target_group_id = "lbtg-3f7d5n2q"

  filters = [
    {
      name   = "TargetIp"
      values = ["10.0.1.15", "10.0.1.16"]
    },
  ]
}

output "instance_id" {
  value = data.tencentcloud_alb_p0_verify.instance.id
}

output "instance_target_group_id" {
  value = data.tencentcloud_alb_p0_verify.instance.target_group_id
}

output "filtered_filter_name" {
  value = data.tencentcloud_alb_p0_verify.ip_filtered.filters[0].name
}

output "filtered_filter_values" {
  value = data.tencentcloud_alb_p0_verify.ip_filtered.filters[0].values
}

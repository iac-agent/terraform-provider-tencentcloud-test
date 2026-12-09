provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_alb_p0_verify maps DescribeTargetGroupTargets (ALB v2025-10-30,
# read-only): it returns the backend services (targets) of an existing target
# group. Required query input: target_group_id. Optional query input: filters
# (list of object{name, values}).
data "tencentcloud_alb_p0_verify" "required_only" {
  target_group_id = "lbtg-8p2k9x1m"
}

# Same query input with the optional filters block supplied (Name=TargetId,
# effective for Instance-type target groups).
data "tencentcloud_alb_p0_verify" "instance_filtered" {
  target_group_id = "lbtg-3f7d5n2q"

  filters = [
    {
      name   = "TargetId"
      values = ["ins-6t2p9w4x", "ins-2k8v5n1d"]
    },
  ]
}

# Two filters in one block (tag-style filter path), to cover repeated elements.
data "tencentcloud_alb_p0_verify" "multi_filtered" {
  target_group_id = "lbtg-9d4s7m3c"

  filters = [
    {
      name   = "TargetIp"
      values = ["10.0.1.15"]
    },
    {
      name   = "tag:env"
      values = ["test"]
    },
  ]
}

output "required_only_id" {
  value = data.tencentcloud_alb_p0_verify.required_only.id
}

output "required_only_target_group_id" {
  value = data.tencentcloud_alb_p0_verify.required_only.target_group_id
}

output "instance_filtered_name" {
  value = data.tencentcloud_alb_p0_verify.instance_filtered.filters[0].name
}

output "instance_filtered_values" {
  value = data.tencentcloud_alb_p0_verify.instance_filtered.filters[0].values
}

output "multi_filtered_names" {
  value = [for f in data.tencentcloud_alb_p0_verify.multi_filtered.filters : f.name]
}

output "multi_filtered_second_values" {
  value = data.tencentcloud_alb_p0_verify.multi_filtered.filters[1].values
}

output "instance_filtered_target_count" {
  value = length(data.tencentcloud_alb_p0_verify.instance_filtered.targets)
}

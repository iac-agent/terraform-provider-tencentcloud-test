provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# A prepaid standard bastion host with the newly added ioa_resource,
# package_ioa_user_count and package_ioa_bandwidth zero-trust extension
# package parameters. Create calls CreateResource + DeployResource +
# DescribeResources (bh v2023-04-18); read calls DescribeResources.
resource "tencentcloud_bh_resource" "ioa" {
  deploy_region          = "ap-guangzhou"
  deploy_zone            = "ap-guangzhou-3"
  vpc_id                 = "vpc-mock0001"
  subnet_id              = "subnet-mock0001"
  vpc_cidr_block         = "10.0.0.0/16"
  cidr_block             = "10.0.1.0/24"
  resource_edition       = "standard"
  resource_node          = 1
  time_unit              = "m"
  time_span              = 1
  pay_mode               = 1
  auto_renew_flag        = 1
  web_access             = 1
  client_access          = 1
  intranet_access        = 1
  external_access        = 0
  trial                  = 0
  share_clb              = 0
  ioa_resource           = 1
  package_ioa_user_count = 2
  package_ioa_bandwidth  = 1
}

# A basic prepaid pro bastion host without the new package parameters; the
# unset Optional fields keep the configured defaults (0 / not set).
resource "tencentcloud_bh_resource" "plain" {
  deploy_region    = "ap-guangzhou"
  deploy_zone      = "ap-guangzhou-3"
  vpc_id           = "vpc-mock0002"
  subnet_id        = "subnet-mock0002"
  vpc_cidr_block   = "10.0.0.0/16"
  cidr_block       = "10.0.2.0/24"
  resource_edition = "pro"
  resource_node    = 2
  time_unit        = "m"
  time_span        = 1
  pay_mode         = 1
  auto_renew_flag  = 0
  web_access       = 0
  client_access    = 0
  intranet_access  = 0
  external_access  = 0
  trial                  = 0
  share_clb              = 0
  ioa_resource           = 0
  package_ioa_user_count = 0
  package_ioa_bandwidth  = 0
}

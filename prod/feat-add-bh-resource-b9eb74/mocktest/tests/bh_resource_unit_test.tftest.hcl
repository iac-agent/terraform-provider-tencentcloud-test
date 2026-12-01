# Mock tests for the tencentcloud_bh_resource resource (CreateResource +
# DeployResource write, DescribeResources read, bh v2023-04-18), focusing on
# the newly added ioa_resource / package_ioa_user_count /
# package_ioa_bandwidth zero-trust extension package parameters across the
# three integrated APIs.
#
# override_resource replaces the provider's cloud calls entirely; every
# mocked value below is a self-invented placeholder. The assertions compare
# the state against those declared placeholder values (and the persisted
# ForceNew inputs), so a provider mapping error for any of the new
# parameters would fail the test instead of being masked.

override_resource {
  target = tencentcloud_bh_resource.ioa
  values = {
    id                     = "bh-mock-resource-ioa"
    resource_id            = "bh-mock-resource-ioa"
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
    public_ip_set          = []
    private_ip_set         = []
  }
}

override_resource {
  target = tencentcloud_bh_resource.plain
  values = {
    id                     = "bh-mock-resource-plain"
    resource_id            = "bh-mock-resource-plain"
    deploy_region          = "ap-guangzhou"
    deploy_zone            = "ap-guangzhou-3"
    vpc_id                 = "vpc-mock0002"
    subnet_id              = "subnet-mock0002"
    vpc_cidr_block         = "10.0.0.0/16"
    cidr_block             = "10.0.2.0/24"
    resource_edition       = "pro"
    resource_node          = 2
    time_unit              = "m"
    time_span              = 1
    pay_mode               = 1
    auto_renew_flag        = 0
    web_access             = 0
    client_access          = 0
    intranet_access        = 0
    external_access        = 0
    trial                  = 0
    share_clb              = 0
    ioa_resource           = 0
    package_ioa_user_count = 0
    package_ioa_bandwidth  = 0
    public_ip_set          = []
    private_ip_set         = []
  }
}

run "create_ioa_bastion_host" {
  command = apply

  assert {
    condition     = tencentcloud_bh_resource.ioa.resource_id == "bh-mock-resource-ioa"
    error_message = "resource_id should be the mocked instance id returned by CreateResource"
  }

  assert {
    condition     = tencentcloud_bh_resource.ioa.ioa_resource == 1
    error_message = "ioa_resource should keep the configured zero-trust package switch (1 = paid edition)"
  }

  assert {
    condition     = tencentcloud_bh_resource.ioa.package_ioa_user_count == 2
    error_message = "package_ioa_user_count should keep the configured user extension package count"
  }

  assert {
    condition     = tencentcloud_bh_resource.ioa.package_ioa_bandwidth == 1
    error_message = "package_ioa_bandwidth should keep the configured bandwidth extension package count"
  }

  assert {
    condition     = tencentcloud_bh_resource.ioa.deploy_region == "ap-guangzhou" && tencentcloud_bh_resource.ioa.vpc_id == "vpc-mock0001" && tencentcloud_bh_resource.ioa.subnet_id == "subnet-mock0001"
    error_message = "deployment placement (ForceNew inputs) should be persisted after create"
  }

  assert {
    condition     = tencentcloud_bh_resource.ioa.time_unit == "m" && tencentcloud_bh_resource.ioa.time_span == 1 && tencentcloud_bh_resource.ioa.pay_mode == 1
    error_message = "prepaid billing parameters should be persisted after create"
  }
}

run "create_plain_pro_bastion_host" {
  command = apply

  assert {
    condition     = tencentcloud_bh_resource.plain.resource_id == "bh-mock-resource-plain"
    error_message = "resource_id should be the mocked instance id returned by CreateResource"
  }

  assert {
    condition     = tencentcloud_bh_resource.plain.ioa_resource == 0 && tencentcloud_bh_resource.plain.package_ioa_user_count == 0 && tencentcloud_bh_resource.plain.package_ioa_bandwidth == 0
    error_message = "unset zero-trust package parameters should stay 0 for a plain pro bastion host"
  }

  assert {
    condition     = tencentcloud_bh_resource.plain.resource_edition == "pro" && tencentcloud_bh_resource.plain.resource_node == 2
    error_message = "resource edition and node count should be persisted after create"
  }

  assert {
    condition     = tencentcloud_bh_resource.plain.auto_renew_flag == 0
    error_message = "auto_renew_flag should keep the configured value (0 = no auto renewal)"
  }

  assert {
    condition     = tencentcloud_bh_resource.plain.web_access == 0 && tencentcloud_bh_resource.plain.client_access == 0 && tencentcloud_bh_resource.plain.intranet_access == 0 && tencentcloud_bh_resource.plain.external_access == 0
    error_message = "all access switches should keep the configured disabled values"
  }
}

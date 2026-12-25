provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# A Doris cluster created with the newly added eip parameter (elastic network
# interface address, source API DescribeInstance read-back). Create calls
# CreateInstanceNew, read calls DescribeInstance. Optional parameters
# (ha_type / case_sensitive / tags) are all set so the full schema path is
# exercised; the mocked cloud read-back returns a different eip than the
# config value to mirror the real "read-back wins" behavior.
resource "tencentcloud_cdwdoris_instance" "with_eip" {
  zone            = "ap-guangzhou-6"
  ha_flag         = true
  user_vpc_id     = "vpc-mock0001"
  user_subnet_id  = "subnet-mock0001"
  product_version = "3.0.3-1"
  instance_name   = "tf-mock-cdwdoris-eip"
  doris_user_pwd  = "Mock-Pwd-0001"

  fe_spec {
    spec_name = "mock.fe.spec"
    count     = 3
    disk_size = 100
  }

  be_spec {
    spec_name = "mock.be.spec"
    count     = 2
    disk_size = 200
  }

  charge_properties {
    charge_type = "POSTPAID_BY_HOUR"
  }

  ha_type        = 1
  case_sensitive = 1

  workload_group_status = "open"

  eip = "119.29.100.100"

  tags {
    tag_key   = "env"
    tag_value = "mock"
  }
}

# A minimal Doris cluster without any of the optional parameters (eip /
# ha_type / case_sensitive / tags unset); plan must succeed with them
# defaulted, and the mocked null eip read-back stays empty.
resource "tencentcloud_cdwdoris_instance" "minimal" {
  zone            = "ap-guangzhou-6"
  ha_flag         = false
  user_vpc_id     = "vpc-mock0001"
  user_subnet_id  = "subnet-mock0001"
  product_version = "3.0.3-1"
  instance_name   = "tf-mock-cdwdoris-min"
  doris_user_pwd  = "Mock-Pwd-0002"

  fe_spec {
    spec_name = "mock.fe.spec.min"
    count     = 1
    disk_size = 100
  }

  be_spec {
    spec_name = "mock.be.spec.min"
    count     = 2
    disk_size = 200
  }

  charge_properties {
    charge_type = "PREPAID"
  }

  workload_group_status = "close"
}

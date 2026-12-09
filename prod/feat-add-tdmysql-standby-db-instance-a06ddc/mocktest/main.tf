provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  primary_instance_id = "tdsql-mock-primary001"
  standby_instance_id = "tdsql-mock-standby1"
}

# TDSQL Boundless standby (disaster recovery) instance with all Optional
# attributes omitted - only the Required parameters are set. Must plan and
# apply cleanly against the schema.
resource "tencentcloud_tdmysql_standby_db_instance" "minimal" {
  primary_instance_id = local.primary_instance_id
  zone                = "ap-guangzhou-3"
  vpc_id              = "vpc-mock0001"
  subnet_id           = "subnet-mock0001"
  spec_code           = "mock-spedic-4C8G"
  disk                = 100
  storage_node_num    = 2
  replications        = 3
}

# TDSQL Boundless standby instance with a representative set of Optional
# attributes filled in; exercises list / nested list / set attributes.
resource "tencentcloud_tdmysql_standby_db_instance" "full" {
  primary_instance_id      = local.primary_instance_id
  zone                     = "ap-guangzhou-4"
  vpc_id                   = "vpc-mock0001"
  subnet_id                = "subnet-mock0001"
  spec_code                = "mock-spedic-4C8G"
  disk                     = 200
  storage_node_num         = 2
  replications             = 5
  full_replications        = 0
  instance_name            = "tf-mock-standby"
  time_unit                = "m"
  time_span                = 1
  storage_node_cpu         = 4
  storage_node_mem         = 8
  pay_mode                 = "0"
  vport                    = 3306
  zones                    = ["ap-guangzhou-3", "ap-guangzhou-4"]
  auto_voucher             = false
  instance_type            = "hybrid"
  storage_type             = "CLOUD_HSSD"
  primary_instance_region  = "ap-guangzhou"
  instance_mode            = "normal"
  password                 = "MockPassw0rd!"
  security_group_ids       = ["sg-mock0001", "sg-mock0002"]

  resource_tags = [
    {
      tag_key   = "createdBy"
      tag_value = "terraform"
    },
    {
      tag_key   = "env"
      tag_value = "mocktest"
    },
  ]
}

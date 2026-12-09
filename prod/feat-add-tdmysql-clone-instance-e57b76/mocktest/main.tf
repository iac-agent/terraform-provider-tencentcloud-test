provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full create-time configuration: every required CreateCloneInstance input plus
# a representative subset of the optional ones (tags, multi-AZ, security groups,
# recovery point).
resource "tencentcloud_tdmysql_clone_instance" "full" {
  zone               = "ap-guangzhou-3"
  vpc_id             = "vpc-mock12345"
  subnet_id          = "subnet-mock12345"
  spec_code          = "c4s4.2xlarge"
  disk               = 200
  storage_node_num   = 2
  source_instance_id = "tdsqlc-mock-source01"

  instance_name      = "mock-clone-instance"
  backup_name        = "mock-backup-20240601"
  create_version     = "8.0"
  vport              = 3307
  recover_time       = "2024-06-01 12:00:00"
  instance_type      = "separate"
  storage_type       = "CLOUD_HSSD"
  instance_mode      = "normal"
  full_replications  = 2
  storage_node_cpu   = 4
  storage_node_mem   = 8

  zones              = ["ap-guangzhou-3", "ap-guangzhou-4"]
  security_group_ids = ["sg-mock12345"]

  resource_tags = [
    {
      tag_key   = "env"
      tag_value = "mock"
    },
  ]
}

# Minimal configuration: only the required CreateCloneInstance inputs, all
# optional attributes omitted (Optional+Computed instance_name/vport/storage_type
# default to null/unknown and must still plan cleanly).
resource "tencentcloud_tdmysql_clone_instance" "minimal" {
  zone               = "ap-guangzhou-3"
  vpc_id             = "vpc-mock12345"
  subnet_id          = "subnet-mock12345"
  spec_code          = "c4s4.2xlarge"
  disk               = 100
  storage_node_num   = 2
  source_instance_id = "tdsqlc-mock-source02"
}

locals {
  name_suffix = "via-locals"
}

# Config from variables and locals: exercises variable/locals interpolation
# into required and optional attributes.
variable "clone_spec_code" {
  type    = string
  default = "c4s8.2xlarge"
}

variable "clone_disk" {
  type    = number
  default = 300
}

resource "tencentcloud_tdmysql_clone_instance" "from_vars" {
  zone               = var.region == "ap-guangzhou" ? "ap-guangzhou-3" : "ap-shanghai-1"
  vpc_id             = "vpc-mock12345"
  subnet_id          = "subnet-mock12345"
  spec_code          = var.clone_spec_code
  disk               = var.clone_disk
  storage_node_num   = 3
  source_instance_id = "tdsqlc-mock-source03"
  instance_name      = "mock-clone-${local.name_suffix}"
}

# In-place update scenario: changing instance_name / vport / security_group_ids
# maps to ModifyInstanceName / ModifyDBInstanceVPort / ModifyDBInstanceSecurityGroups.
resource "tencentcloud_tdmysql_clone_instance" "update_in_place" {
  zone               = "ap-guangzhou-3"
  vpc_id             = "vpc-mock12345"
  subnet_id          = "subnet-mock12345"
  spec_code          = "c4s4.2xlarge"
  disk               = 200
  storage_node_num   = 2
  source_instance_id = "tdsqlc-mock-source04"

  instance_name      = "mock-clone-before"
  vport              = 3306
  security_group_ids = ["sg-mock00001"]
}

# In-place spec/hybrid update scenario: spec_code/storage_type/full_replications/
# hybrid_node_* map to ModifyDBInstance.
resource "tencentcloud_tdmysql_clone_instance" "update_spec" {
  zone               = "ap-guangzhou-3"
  vpc_id             = "vpc-mock12345"
  subnet_id          = "subnet-mock12345"
  spec_code          = "c4s4.2xlarge"
  disk               = 200
  storage_node_num   = 2
  source_instance_id = "tdsqlc-mock-source05"

  storage_type       = "CLOUD_HSSD"
  full_replications  = 2
  hybrid_node_cpu    = 4
  hybrid_node_mem    = 8
  hybrid_node_num    = 2
}

output "full_clone_id" {
  value = tencentcloud_tdmysql_clone_instance.full.id
}

output "full_clone_name" {
  value = tencentcloud_tdmysql_clone_instance.full.instance_name
}

output "minimal_zones" {
  value = tencentcloud_tdmysql_clone_instance.minimal.zones
}

output "from_vars_name" {
  value = tencentcloud_tdmysql_clone_instance.from_vars.instance_name
}

output "update_in_place_port" {
  value = tencentcloud_tdmysql_clone_instance.update_in_place.vport
}

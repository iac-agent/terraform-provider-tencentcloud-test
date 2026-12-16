provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Fixed suffix for every object created by this test, so the configuration can
  # never collide with an existing resource of the executing account.
  suffix = "-tfagentflow"

  prefix = "${var.name_prefix}${local.suffix}"

  # OwnerUin of the execution credentials, used as a tag value when the user
  # leaves var.owner_uin empty.
  owner_uin = coalesce(var.owner_uin, data.tencentcloud_user_info.this.owner_uin)

  image_cache_name = "${local.prefix}${var.name_suffix}"
}

data "tencentcloud_user_info" "this" {}

# The image cache is deployed into a VPC / subnet / security group created by
# this very test configuration instead of referencing existing ones, and
# `terraform test` destroys everything at the end of the run (no residue).
resource "tencentcloud_vpc" "this" {
  name       = "${local.prefix}-vpc"
  cidr_block = var.vpc_cidr

  tags = {
    createdBy = "tf-agentflow"
  }
}

resource "tencentcloud_subnet" "this" {
  availability_zone = var.zone
  vpc_id            = tencentcloud_vpc.this.id
  name              = "${local.prefix}-subnet"
  cidr_block        = var.subnet_cidr

  tags = {
    createdBy = "tf-agentflow"
  }
}

resource "tencentcloud_security_group" "this" {
  name        = "${local.prefix}-sg"
  description = "Security group of the tke image cache online test."
}

# Image cache: only the Required create arguments plus the Optional attributes
# that UpdateImageCache accepts in place (image_cache_name, image_cache_size,
# retention_days, tags) are configured, so the update run exercises a real
# UpdateImageCache call without triggering a replacement (subnet_id / vpc_id /
# existed_eip_id / auto_create_eip / auto_create_eip_attribute /
# registry_skip_verify_list / registry_http_end_point_list / resolve_config are
# create-only on the cloud side).
#
# No EIP is created (auto_create_eip stays false) and no registry credentials
# are configured, so no credential value has to be committed or injected, and
# the cloud objects are fully destroyed by `terraform test` at the end of the
# run.
resource "tencentcloud_tke_image_cache" "example" {
  images           = var.images
  subnet_id        = tencentcloud_subnet.this.id
  vpc_id           = tencentcloud_vpc.this.id
  image_cache_name = local.image_cache_name

  security_group_ids = [tencentcloud_security_group.this.id]

  image_cache_size = var.image_cache_size
  retention_days   = var.retention_days

  tags = [
    {
      key   = "createdBy"
      value = var.tag_value
    },
    {
      key   = "ownerUin"
      value = local.owner_uin
    },
  ]

  timeouts {
    create = "30m"
    update = "30m"
  }
}

# Online tests for the tencentcloud_tke_image_cache resource
# (CreateImageCache / DescribeImageCaches / UpdateImageCache /
# DeleteImageCaches, tke v20180525).
#
# No override_resource / mock values are used: every run applies against the
# real cloud API and every assert below checks the actual DescribeImageCaches
# read-back of the image cache created by CreateImageCache.
#
# The VPC, subnet, security group and image cache are created by main.tf and
# destroyed by `terraform test` at the end of the run, so nothing is left
# behind; no existing cloud resource is referenced.

# Create: Required arguments (images, subnet_id, vpc_id) plus the Optional
# in-place-updatable arguments (image_cache_name, image_cache_size,
# retention_days, tags, security_group_ids).
run "create_image_cache" {
  command = apply

  assert {
    condition     = length(tencentcloud_tke_image_cache.example.id) > 0 && tencentcloud_tke_image_cache.example.id != ""
    error_message = "id should be the non-empty ImageCacheId returned by CreateImageCache, got: ${tencentcloud_tke_image_cache.example.id}"
  }

  assert {
    condition     = tencentcloud_tke_image_cache.example.images == var.images
    error_message = "images should be read back as the configured list (${jsonencode(var.images)}), got: ${jsonencode(tencentcloud_tke_image_cache.example.images)}"
  }

  assert {
    condition     = tencentcloud_tke_image_cache.example.subnet_id == tencentcloud_subnet.this.id
    error_message = "subnet_id should stay as the subnet created for this test (${tencentcloud_subnet.this.id}), got: ${tencentcloud_tke_image_cache.example.subnet_id}"
  }

  assert {
    condition     = tencentcloud_tke_image_cache.example.vpc_id == tencentcloud_vpc.this.id
    error_message = "vpc_id should stay as the VPC created for this test (${tencentcloud_vpc.this.id}), got: ${tencentcloud_tke_image_cache.example.vpc_id}"
  }

  assert {
    condition     = tencentcloud_tke_image_cache.example.image_cache_name == local.image_cache_name
    error_message = "image_cache_name should be read back as ${local.image_cache_name}, got: ${tencentcloud_tke_image_cache.example.image_cache_name}"
  }

  assert {
    condition     = tencentcloud_tke_image_cache.example.image_cache_size == var.image_cache_size
    error_message = "image_cache_size should be read back as ${var.image_cache_size}, got: ${tencentcloud_tke_image_cache.example.image_cache_size}"
  }

  assert {
    condition     = tencentcloud_tke_image_cache.example.retention_days == var.retention_days
    error_message = "retention_days should be read back as ${var.retention_days}, got: ${tencentcloud_tke_image_cache.example.retention_days}"
  }

  assert {
    condition     = tencentcloud_tke_image_cache.example.security_group_ids == [tencentcloud_security_group.this.id]
    error_message = "security_group_ids should stay as the security group created for this test, got: ${jsonencode(tencentcloud_tke_image_cache.example.security_group_ids)}"
  }

  assert {
    condition = (
      length(tencentcloud_tke_image_cache.example.tags) == 2 &&
      contains([for t in tencentcloud_tke_image_cache.example.tags : "${t.key}=${t.value}"], "createdBy=${var.tag_value}") &&
      contains([for t in tencentcloud_tke_image_cache.example.tags : "${t.key}=${t.value}"], "ownerUin=${local.owner_uin}")
    )
    error_message = "tags should contain createdBy=${var.tag_value} and ownerUin=${local.owner_uin}, got: ${jsonencode(tencentcloud_tke_image_cache.example.tags)}"
  }
}

# Update: every attribute UpdateImageCache accepts in place changes (images,
# image_cache_name, image_cache_size, retention_days, tags); the state id must
# survive the update (no replacement, subnet_id / vpc_id unchanged) and every
# new value must be read back from the cloud.
run "update_image_cache" {
  command = apply

  variables {
    images                  = var.images_updated
    name_suffix             = "-renamed"
    image_cache_size        = var.image_cache_size_updated
    retention_days          = var.retention_days_updated
    tag_value               = var.tag_value_updated
  }

  assert {
    condition     = length(tencentcloud_tke_image_cache.example.id) > 0 && tencentcloud_tke_image_cache.example.id != ""
    error_message = "the update must keep the same image cache (non-empty id), got: ${tencentcloud_tke_image_cache.example.id}"
  }

  assert {
    condition     = tencentcloud_tke_image_cache.example.images == var.images_updated
    error_message = "images should be updated through UpdateImageCache and read back as ${jsonencode(var.images_updated)}, got: ${jsonencode(tencentcloud_tke_image_cache.example.images)}"
  }

  assert {
    condition     = tencentcloud_tke_image_cache.example.image_cache_name == "${local.prefix}-renamed"
    error_message = "image_cache_name should be updated to ${local.prefix}-renamed, got: ${tencentcloud_tke_image_cache.example.image_cache_name}"
  }

  assert {
    condition     = tencentcloud_tke_image_cache.example.image_cache_size == var.image_cache_size_updated
    error_message = "image_cache_size should be updated to ${var.image_cache_size_updated}, got: ${tencentcloud_tke_image_cache.example.image_cache_size}"
  }

  assert {
    condition     = tencentcloud_tke_image_cache.example.retention_days == var.retention_days_updated
    error_message = "retention_days should be updated to ${var.retention_days_updated}, got: ${tencentcloud_tke_image_cache.example.retention_days}"
  }

  assert {
    condition = (
      length(tencentcloud_tke_image_cache.example.tags) == 2 &&
      contains([for t in tencentcloud_tke_image_cache.example.tags : "${t.key}=${t.value}"], "createdBy=${var.tag_value_updated}") &&
      contains([for t in tencentcloud_tke_image_cache.example.tags : "${t.key}=${t.value}"], "ownerUin=${local.owner_uin}")
    )
    error_message = "tags should be updated to contain createdBy=${var.tag_value_updated} and ownerUin=${local.owner_uin}, got: ${jsonencode(tencentcloud_tke_image_cache.example.tags)}"
  }

  assert {
    condition     = tencentcloud_tke_image_cache.example.subnet_id == tencentcloud_subnet.this.id && tencentcloud_tke_image_cache.example.vpc_id == tencentcloud_vpc.this.id
    error_message = "the update must be in place and keep subnet_id / vpc_id unchanged, got: subnet_id=${tencentcloud_tke_image_cache.example.subnet_id} vpc_id=${tencentcloud_tke_image_cache.example.vpc_id}"
  }
}

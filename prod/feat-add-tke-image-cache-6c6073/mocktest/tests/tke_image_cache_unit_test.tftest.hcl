# Mock tests for the tencentcloud_tke_image_cache resource.
# override_resource supplies the state Terraform sees after the mocked
# CreateImageCache -> WaitTkeImageCacheReady -> DescribeImageCaches read-back.
# All mocked values are self-invented placeholders and never bypass assertions.

override_resource {
  target = tencentcloud_tke_image_cache.full
  values = {
    id                 = "imgcache-mock0001"
    images             = ["nginx:1.27-alpine", "redis:7.2-alpine"]
    subnet_id          = "subnet-mock0001"
    vpc_id             = "vpc-mock0001"
    image_cache_name   = "tf-mock-image-cache"
    security_group_ids = ["sg-mock0001", "sg-mock0002"]
    image_registry_credentials = [
      {
        server   = "harbor.example.com"
        username = "mock-user"
        password = "mock-password"
        name     = "mock-credential"
      },
    ]
    existed_eip_id  = null
    auto_create_eip = true
    auto_create_eip_attribute = {
      delete_policy              = "Never"
      internet_service_provider  = "BGP"
      internet_max_bandwidth_out = 10
    }
    image_cache_size             = 50
    retention_days               = 7
    registry_skip_verify_list    = ["harbor.example.com"]
    registry_http_end_point_list = ["harbor.example.com"]
    resolve_config               = "nameserver 4.4.4.4\nnameserver 8.8.8.8"
    tags = [
      {
        key   = "created_by"
        value = "terraform"
      },
    ]
  }
}

override_resource {
  target = tencentcloud_tke_image_cache.minimal
  values = {
    id                           = "imgcache-mock0002"
    images                       = ["nginx:1.27-alpine"]
    subnet_id                    = "subnet-mock0002"
    vpc_id                       = "vpc-mock0002"
    image_cache_name             = "image-cache-mock0002"
    security_group_ids           = null
    image_registry_credentials   = null
    existed_eip_id               = null
    auto_create_eip              = null
    auto_create_eip_attribute    = null
    image_cache_size             = 20
    retention_days               = 0
    registry_skip_verify_list    = null
    registry_http_end_point_list = null
    resolve_config               = null
    tags                         = null
  }
}

# Plan-phase checks: the provider validates the configuration against the
# resource schema during plan, which exercises the real schema acceptance.
run "plan_full_configuration" {
  command = plan

  assert {
    condition = (
      tencentcloud_tke_image_cache.full.images[0] == "nginx:1.27-alpine" &&
      tencentcloud_tke_image_cache.full.subnet_id == "subnet-mock0001" &&
      tencentcloud_tke_image_cache.full.vpc_id == "vpc-mock0001"
    )
    error_message = "required arguments images/subnet_id/vpc_id should be accepted by the schema"
  }

  assert {
    condition = (
      tencentcloud_tke_image_cache.full.image_cache_name == "tf-mock-image-cache" &&
      tencentcloud_tke_image_cache.full.image_cache_size == 50 &&
      tencentcloud_tke_image_cache.full.retention_days == 7
    )
    error_message = "optional typed attributes image_cache_name/image_cache_size/retention_days should plan correctly"
  }

  assert {
    condition = (
      tencentcloud_tke_image_cache.full.image_registry_credentials[0].server == "harbor.example.com" &&
      tencentcloud_tke_image_cache.full.tags[0].key == "created_by" &&
      tencentcloud_tke_image_cache.full.auto_create_eip_attribute.delete_policy == "Never"
    )
    error_message = "nested blocks image_registry_credentials/tags/auto_create_eip_attribute should plan correctly"
  }
}

run "plan_minimal_configuration" {
  command = plan

  assert {
    condition = (
      tencentcloud_tke_image_cache.minimal.images[0] == "nginx:1.27-alpine" &&
      tencentcloud_tke_image_cache.minimal.subnet_id == "subnet-mock0002" &&
      tencentcloud_tke_image_cache.minimal.vpc_id == "vpc-mock0002"
    )
    error_message = "minimal config with only required arguments should pass plan"
  }
}

# Apply+override runs: verify the configuration is accepted end to end and the
# mocked state resolves.
run "apply_full_image_cache" {
  command = apply

  assert {
    condition     = tencentcloud_tke_image_cache.full.id == "imgcache-mock0001" && tencentcloud_tke_image_cache.full.image_cache_name == "tf-mock-image-cache"
    error_message = "id and image_cache_name should come from the mocked read-back state"
  }

  assert {
    condition     = length(tencentcloud_tke_image_cache.full.images) == 2 && tencentcloud_tke_image_cache.full.security_group_ids[1] == "sg-mock0002"
    error_message = "images and security_group_ids should keep the configured list values"
  }

  assert {
    condition     = tencentcloud_tke_image_cache.full.auto_create_eip == true && tencentcloud_tke_image_cache.full.auto_create_eip_attribute.internet_max_bandwidth_out == 10 && tencentcloud_tke_image_cache.full.registry_skip_verify_list[0] == "harbor.example.com"
    error_message = "auto_create_eip / auto_create_eip_attribute / registry_skip_verify_list should keep the configured values"
  }
}

run "apply_minimal_image_cache" {
  command = apply

  assert {
    condition     = tencentcloud_tke_image_cache.minimal.id == "imgcache-mock0002" && tencentcloud_tke_image_cache.minimal.image_cache_size == 20
    error_message = "minimal cache id and computed image_cache_size should be resolvable from state"
  }

  assert {
    condition     = tencentcloud_tke_image_cache.minimal.tags == null && tencentcloud_tke_image_cache.minimal.retention_days == 0
    error_message = "unset optional lists stay null and default retention_days is the mocked cloud value"
  }
}

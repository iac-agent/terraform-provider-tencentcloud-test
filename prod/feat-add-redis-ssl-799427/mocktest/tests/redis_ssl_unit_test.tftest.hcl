# Mock (apply + override_resource) tests for tencentcloud_redis_ssl.
# In override mode the provider's Create/Read/Update do not execute; all mocked
# values are self-invented placeholders and never bypass the assertions.

override_resource {
  target = tencentcloud_redis_ssl.minimal
  values = {
    id          = "crs-mock0001"
    instance_id = "crs-mock0001"
    ssl_config  = "enabled"
  }
}

override_resource {
  target = tencentcloud_redis_ssl.full
  values = {
    id              = "crs-mock0002"
    instance_id     = "crs-mock0002"
    ssl_config      = "enabled"
    address_type    = 1
    cert_source     = 1
    cert_id         = "cert-mock0001"
    ssl_min_version = "TLSv1.2"
    encryption_mode = "required"
  }
}

override_resource {
  target = tencentcloud_redis_ssl.disabled
  values = {
    id              = "crs-mock0003"
    instance_id     = "crs-mock0003"
    ssl_config      = "disabled"
    ssl_min_version = "TLSv1.2"
    encryption_mode = "flexible"
  }
}

run "create_redis_ssl_minimal" {
  command = apply

  assert {
    condition     = tencentcloud_redis_ssl.minimal.id == "crs-mock0001"
    error_message = "id should be the instance id used as resource id"
  }

  assert {
    condition     = output.minimal_id == "crs-mock0001"
    error_message = "output minimal_id should resolve from the resource id"
  }

  assert {
    condition     = tencentcloud_redis_ssl.minimal.instance_id == "crs-mock0001" && tencentcloud_redis_ssl.minimal.ssl_config == "enabled"
    error_message = "instance_id / ssl_config should keep the configured values"
  }

  assert {
    condition     = tencentcloud_redis_ssl.minimal.address_type != null && tencentcloud_redis_ssl.minimal.cert_source != null && tencentcloud_redis_ssl.minimal.cert_id != null
    error_message = "omitted Optional+Computed attributes should be resolved (non-null) after apply"
  }
}

run "create_redis_ssl_full" {
  command = apply

  assert {
    condition     = tencentcloud_redis_ssl.full.id == "crs-mock0002"
    error_message = "id should be the instance id used as resource id"
  }

  assert {
    condition     = tencentcloud_redis_ssl.full.address_type == 1 && tencentcloud_redis_ssl.full.cert_source == 1
    error_message = "address_type / cert_source should keep the configured values"
  }

  assert {
    condition     = tencentcloud_redis_ssl.full.cert_id == "cert-mock0001" && tencentcloud_redis_ssl.full.ssl_min_version == "TLSv1.2" && tencentcloud_redis_ssl.full.encryption_mode == "required"
    error_message = "cert_id / ssl_min_version / encryption_mode should keep the configured values"
  }

  assert {
    condition     = output.full_ssl_config == "enabled" && output.full_address_type == 1
    error_message = "outputs full_ssl_config / full_address_type should resolve from the resource attributes"
  }
}

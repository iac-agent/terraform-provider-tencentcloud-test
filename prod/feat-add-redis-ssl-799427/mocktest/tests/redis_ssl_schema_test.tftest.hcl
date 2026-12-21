# Schema-level (plan) tests for tencentcloud_redis_ssl (OpenSSL / CloseSSL,
# redis v20180412). This file intentionally contains no override_resource
# block: the value under test is the provider schema itself, i.e. that the
# configuration (including the newly added Optional fields address_type /
# cert_source / cert_id / ssl_min_version / encryption_mode) is accepted by the
# provider during plan.

run "plan_minimal_only_required" {
  command = plan

  assert {
    condition     = tencentcloud_redis_ssl.minimal.instance_id == "crs-mock0001" && tencentcloud_redis_ssl.minimal.ssl_config == "enabled"
    error_message = "plan should accept a config with only the Required attributes instance_id/ssl_config"
  }
}

run "plan_full_with_optional" {
  command = plan

  assert {
    condition     = tencentcloud_redis_ssl.full.address_type == 1 && tencentcloud_redis_ssl.full.cert_source == 1
    error_message = "plan should keep the configured numeric Optional attributes address_type/cert_source"
  }

  assert {
    condition     = tencentcloud_redis_ssl.full.cert_id == "cert-mock0001" && tencentcloud_redis_ssl.full.ssl_min_version == "TLSv1.2" && tencentcloud_redis_ssl.full.encryption_mode == "required"
    error_message = "plan should keep the configured string Optional attributes cert_id/ssl_min_version/encryption_mode"
  }
}

run "plan_disabled_config" {
  command = plan

  assert {
    condition     = tencentcloud_redis_ssl.disabled.ssl_config == "disabled" && tencentcloud_redis_ssl.disabled.instance_id == "crs-mock0003"
    error_message = "plan should accept ssl_config = disabled with instance_id"
  }
}

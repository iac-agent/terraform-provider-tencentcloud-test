provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ==============================================================================
# Resource block(s) for tencentcloud_redis_ssl (OpenSSL / CloseSSL, redis v20180412).
# ==============================================================================

# Minimal configuration: only the two Required attributes (instance_id, ssl_config).
resource "tencentcloud_redis_ssl" "minimal" {
  instance_id = "crs-mock0001"
  ssl_config  = "enabled"
}

# Full configuration: fills in the newly added Optional fields
# (address_type / cert_source / cert_id / ssl_min_version / encryption_mode).
resource "tencentcloud_redis_ssl" "full" {
  instance_id     = "crs-mock0002"
  ssl_config      = "enabled"
  address_type    = 1
  cert_source     = 1
  cert_id         = "cert-mock0001"
  ssl_min_version = "TLSv1.2"
  encryption_mode = "required"
}

# SSL disabled configuration for the same schema.
resource "tencentcloud_redis_ssl" "disabled" {
  instance_id     = "crs-mock0003"
  ssl_config      = "disabled"
  ssl_min_version = "TLSv1.2"
  encryption_mode = "flexible"
}

output "minimal_id" {
  value = tencentcloud_redis_ssl.minimal.id
}

output "full_ssl_config" {
  value = tencentcloud_redis_ssl.full.ssl_config
}

output "full_address_type" {
  value = tencentcloud_redis_ssl.full.address_type
}

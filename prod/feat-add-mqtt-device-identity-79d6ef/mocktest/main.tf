provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full device identity: exercises every configurable attribute accepted by the
# schema (instance_id / device_id Required; status / primary_key /
# secondary_key / propagating_properties Optional+Computed).
resource "tencentcloud_mqtt_device_identity" "full" {
  instance_id   = "mqtt-mock0001"
  device_id     = "tf-mock-device-full"
  status        = "1"
  primary_key   = "dGYtbW9jay1wcmltYXJ5LWtleQ=="
  secondary_key = "dGYtbW9jay1zZWNvbmRhcnkta2V5"

  propagating_properties = [
    {
      key   = "env"
      value = "mocktest"
    },
    {
      key   = "owner"
      value = "tf"
    },
  ]
}

# Minimal device identity: only the two Required arguments; every Optional
# argument is omitted (Optional+Computed, cloud defaults / auto-generated).
resource "tencentcloud_mqtt_device_identity" "minimal" {
  instance_id = "mqtt-mock0002"
  device_id   = "tf-mock-device-minimal"
}

output "device_identity_ids" {
  description = "Composite ids (instance_id#device_id) of the mocked device identities."
  value = [
    tencentcloud_mqtt_device_identity.full.id,
    tencentcloud_mqtt_device_identity.minimal.id,
  ]
}

output "full_status" {
  description = "Status reported by the mocked read-back of the 'full' device identity."
  value       = tencentcloud_mqtt_device_identity.full.status
}

output "full_primary_key" {
  description = "Primary key of the 'full' device identity (schema-sensitive attribute)."
  value       = nonsensitive(tencentcloud_mqtt_device_identity.full.primary_key)
}

output "full_propagating_keys" {
  description = "Propagating property keys of the 'full' device identity."
  value       = sort([for p in tencentcloud_mqtt_device_identity.full.propagating_properties : p.key])
}

output "device_identity_by_device_id" {
  description = "Lookup device_id -> id over the mocked device identities."
  value = {
    for d in [tencentcloud_mqtt_device_identity.full, tencentcloud_mqtt_device_identity.minimal] : d.device_id => d.id
  }
}

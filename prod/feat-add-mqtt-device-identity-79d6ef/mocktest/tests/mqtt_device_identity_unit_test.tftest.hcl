# Mock tests for tencentcloud_mqtt_device_identity (mqtt v20240516):
# CreateDeviceIdentity write, DescribeDeviceIdentity / DescribeDeviceIdentities
# read, ModifyDeviceIdentity update, DeleteDeviceIdentity delete.
#
# Schema authority (access assessment JSON):
#   Required: instance_id (string), device_id (string)
#   Optional+Computed: status (string "1"/"2"), primary_key (string, sensitive),
#                      secondary_key (string, sensitive),
#                      propagating_properties (collection of {key, value})
#   Computed: id (composite instance_id#device_id)
#
# Coverage:
#  1. plan with the full config  -> schema accepts every Optional argument;
#  2. plan with the minimal config (Required only) -> Optional attributes may
#     be omitted;
#  3. apply with override_resource -> configuration accepted, references /
#     outputs resolve;
#  4. Required-argument negatives (neg_missing_instance_id /
#     neg_missing_device_id) are verified from the command line
#     (negatives/ + run_negatives.sh) because "Missing required argument" is a
#     Terraform core configuration error that expect_failures cannot capture.

override_resource {
  target = tencentcloud_mqtt_device_identity.full
  values = {
    id           = "mqtt-mock0001#tf-mock-device-full"
    status       = "1"
    primary_key  = "dGYtbW9jay1wcmltYXJ5LWtleQ=="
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
}

override_resource {
  target = tencentcloud_mqtt_device_identity.minimal
  values = {
    id           = "mqtt-mock0002#tf-mock-device-minimal"
    status       = "1"
    primary_key  = "dGYtbW9jay1hdXRvLXByaW1hcnk="
    secondary_key = "dGYtbW9jay1hdXRvLXNlY29uZGFyeQ=="
  }
}

# Schema: a configuration carrying only the Required arguments must plan
# cleanly (status / primary_key / secondary_key / propagating_properties are
# Optional+Computed and may be omitted).
run "plan_minimal_required_only" {
  command = plan

  assert {
    condition     = tencentcloud_mqtt_device_identity.minimal.instance_id == "mqtt-mock0002" && tencentcloud_mqtt_device_identity.minimal.device_id == "tf-mock-device-minimal"
    error_message = "minimal configuration with only the Required arguments should pass the provider schema check"
  }
}

# Schema: a configuration exercising every Optional argument (including the
# nested propagating_properties collection and the sensitive keys) must plan
# cleanly with the configured values preserved.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_mqtt_device_identity.full.instance_id == "mqtt-mock0001" && tencentcloud_mqtt_device_identity.full.device_id == "tf-mock-device-full" && tencentcloud_mqtt_device_identity.full.status == "1"
    error_message = "full configuration Required/Optional string arguments should keep their configured values during plan"
  }

  assert {
    condition     = nonsensitive(tencentcloud_mqtt_device_identity.full.primary_key) == "dGYtbW9jay1wcmltYXJ5LWtleQ==" && nonsensitive(tencentcloud_mqtt_device_identity.full.secondary_key) == "dGYtbW9jay1zZWNvbmRhcnkta2V5"
    error_message = "Optional sensitive primary_key / secondary_key should be accepted by the schema"
  }

  assert {
    condition     = length(tencentcloud_mqtt_device_identity.full.propagating_properties) == 2
    error_message = "propagating_properties should be accepted by the schema as a collection of {key, value}"
  }
}

# Apply + override: configuration is accepted, mocked composite id and outputs
# / references resolve.
run "apply_device_identities" {
  command = apply

  assert {
    condition     = output.device_identity_ids == ["mqtt-mock0001#tf-mock-device-full", "mqtt-mock0002#tf-mock-device-minimal"]
    error_message = "device_identity_ids output should resolve both mocked composite ids"
  }

  assert {
    condition     = output.full_status == "1" && output.full_primary_key == "dGYtbW9jay1wcmltYXJ5LWtleQ=="
    error_message = "computed status / primary_key should come from the mocked read-back"
  }

  assert {
    condition     = output.full_propagating_keys == ["env", "owner"]
    error_message = "propagating_properties keys should survive apply and be readable through outputs"
  }

  assert {
    condition     = output.device_identity_by_device_id["tf-mock-device-minimal"] == "mqtt-mock0002#tf-mock-device-minimal" && length(output.device_identity_by_device_id) == 2
    error_message = "device_identity_by_device_id output should map both device ids to their composite ids"
  }
}

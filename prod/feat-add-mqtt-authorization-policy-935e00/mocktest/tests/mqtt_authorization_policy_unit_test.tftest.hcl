# Mock tests for tencentcloud_mqtt_authorization_policy.
#
# override_resource replaces the provider's CRUD callbacks with a fixed state,
# standing in for the read-back from DescribeAuthorizationPolicies after
# Create/Modify: the resource id is "<instance_id>#<policy_id>" and the
# computed policy_id equals the mocked CreateAuthorizationPolicy Id. The
# provider CRUD itself is not executed under override, so the run blocks below
# assert on config acceptance (schema validation), state composition and
# outputs; the two plan runs carry the real schema-validation coverage.

override_resource {
  target = tencentcloud_mqtt_authorization_policy.example
  values = {
    id             = "mqtt-g4qgr3gx#101"
    instance_id    = "mqtt-g4qgr3gx"
    policy_name    = "tf-mock-policy"
    policy_version = 1
    priority       = 10
    effect         = "allow"
    actions        = "connect,pub,sub"
    retain         = 3
    qos            = "0,1,2"
    resources      = "topic-demo"
    username       = "*root*"
    client_id      = "client"
    ip             = "192.168.1.1"
    remark         = "policy remark."
    resource_items = ["$${topic}", "$${clientid}/status"]
    policy_id      = 101
  }
}

override_resource {
  target = tencentcloud_mqtt_authorization_policy.minimal
  values = {
    id             = "mqtt-g4qgr3gx#102"
    instance_id    = "mqtt-g4qgr3gx"
    policy_name    = "tf-mock-policy-minimal"
    policy_version = 1
    priority       = 20
    effect         = "deny"
    actions        = "pub,sub"
    retain         = 1
    qos            = "1,2"
    resources      = null
    username       = null
    client_id      = null
    ip             = null
    remark         = null
    resource_items = null
    policy_id      = 102
  }
}

# Schema-level check: a fully populated configuration passes provider plan
# validation (all required fields plus every optional condition attribute,
# including resource_items).
run "plan_full_config" {
  command = plan

  assert {
    condition     = tencentcloud_mqtt_authorization_policy.example.instance_id == "mqtt-g4qgr3gx"
    error_message = "instance_id should be accepted during plan"
  }

  assert {
    condition     = tencentcloud_mqtt_authorization_policy.example.actions == "connect,pub,sub"
    error_message = "actions should be accepted as a comma-separated string"
  }

  assert {
    condition     = length(tencentcloud_mqtt_authorization_policy.example.resource_items) == 2
    error_message = "resource_items should hold the two configured entries"
  }
}

# Schema-level check: a minimal configuration with only Required attributes
# passes plan validation; Optional attributes stay unset.
run "plan_minimal_config" {
  command = plan

  assert {
    condition     = tencentcloud_mqtt_authorization_policy.minimal.effect == "deny" && tencentcloud_mqtt_authorization_policy.minimal.retain == 1
    error_message = "required effect and retain should be accepted during plan"
  }

  assert {
    condition     = tencentcloud_mqtt_authorization_policy.minimal.resource_items == null
    error_message = "optional resource_items should stay unset when omitted"
  }
}

# apply+override: verifies config acceptance, state composition and outputs;
# it does not exercise provider CRUD (skipped by override).
run "create_authorization_policy" {
  command = apply

  assert {
    condition     = tencentcloud_mqtt_authorization_policy.example.id == "mqtt-g4qgr3gx#101" && output.example_id == "mqtt-g4qgr3gx#101"
    error_message = "resource id and output should expose the mocked instance_id#policy_id id"
  }

  assert {
    condition     = tencentcloud_mqtt_authorization_policy.example.policy_id == 101 && tencentcloud_mqtt_authorization_policy.example.policy_id == 101
    error_message = "computed policy_id should match the mocked CreateAuthorizationPolicy Id"
  }

  assert {
    condition     = tencentcloud_mqtt_authorization_policy.example.effect == "allow" && tencentcloud_mqtt_authorization_policy.example.retain == 3 && tencentcloud_mqtt_authorization_policy.example.qos == "0,1,2"
    error_message = "effect, retain and qos should be retained in state"
  }

  assert {
    condition     = length(tencentcloud_mqtt_authorization_policy.example.resource_items) == 2 && tencentcloud_mqtt_authorization_policy.example.resource_items[0] == "$${topic}" && tencentcloud_mqtt_authorization_policy.example.resource_items[1] == "$${clientid}/status"
    error_message = "mocked resource_items should be retained in state"
  }

  assert {
    condition     = tencentcloud_mqtt_authorization_policy.minimal.id == "mqtt-g4qgr3gx#102" && tencentcloud_mqtt_authorization_policy.minimal.policy_id == 102 && output.minimal_id == "mqtt-g4qgr3gx#102"
    error_message = "minimal resource id, computed policy_id and output should resolve to the mocked policy id"
  }
}

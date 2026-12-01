provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_mqtt_authorization_policy manages MQTT instance authorization
# policies (CreateAuthorizationPolicy / ModifyAuthorizationPolicy /
# DeleteAuthorizationPolicy, read back via DescribeAuthorizationPolicies).
# Its state id is "<instance_id>#<policy_id>" built from the Id returned by
# CreateAuthorizationPolicy.

# Full configuration: all Required attributes plus every Optional condition
# attribute, including the new resource_items list.
resource "tencentcloud_mqtt_authorization_policy" "example" {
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
}

# Minimal configuration: only the Required attributes; every Optional
# attribute (resources/username/client_id/ip/remark/resource_items) omitted.
resource "tencentcloud_mqtt_authorization_policy" "minimal" {
  instance_id    = "mqtt-g4qgr3gx"
  policy_name    = "tf-mock-policy-minimal"
  policy_version = 1
  priority       = 20
  effect         = "deny"
  actions        = "pub,sub"
  retain         = 1
  qos            = "1,2"
}

output "example_id" {
  value = tencentcloud_mqtt_authorization_policy.example.id
}

output "minimal_id" {
  value = tencentcloud_mqtt_authorization_policy.minimal.id
}

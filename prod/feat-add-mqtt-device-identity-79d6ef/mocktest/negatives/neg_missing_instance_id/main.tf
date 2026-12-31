provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

resource "tencentcloud_mqtt_device_identity" "missing_instance_id" {
  device_id = "tf-mock-device-missing-instance-id"
}

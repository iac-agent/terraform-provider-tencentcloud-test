provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Missing Required argument: instance_id
data "tencentcloud_monitor_exporter_integrations" "neg" {
  kind = "mysql-exporter"
}

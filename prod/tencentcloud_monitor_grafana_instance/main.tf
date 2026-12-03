provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

resource "tencentcloud_monitor_grafana_instance" "example" {
  instance_name         = "tf-grafana-instance"
  vpc_id                = "vpc-r8n2q3mc"
  subnet_ids            = ["subnet-7vlrayo3"]
  grafana_init_password = "MyGrafana123!"
  enable_internet       = true
  is_destroy            = true
  auto_voucher          = true
  docker_image          = "grafana:10.2.2"

  tags = {
    created_by = "terraform"
    purpose    = "test"
  }
}

import {
  to = tencentcloud_monitor_grafana_instance.example
  id = "grafana-lsm3x1xk"
}

# ==============================================================================
# Resource / data / action block(s) for the resource under test are appended
# below by the agent. Do not remove or modify the provider block above.
# ==============================================================================

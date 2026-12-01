override_resource {
  target = tencentcloud_monitor_grafana_instance.example
  values = {
    instance_name         = "tf-grafana-instance"
    instance_id           = "grafana-lsm3x1xk"
    vpc_id                = "vpc-r8n2q3mc"
    subnet_ids            = ["subnet-7vlrayo3"]
    grafana_init_password = "MyGrafana123!"
    enable_internet       = true
    is_destroy            = true
    auto_voucher          = true
    docker_image          = "grafana:10.2.2"
    instance_status       = 2
    root_url              = "https://grafana-lsm3x1xk.c.gs.tencentcs.com"
    internet_url          = "https://grafana-lsm3x1xk.c.gs.tencentcs.com"
    internal_url          = "http://10.0.0.5:8080"
  }
}

run "apply_monitor_grafana_instance" {
  command = apply

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.instance_name == "tf-grafana-instance"
    error_message = "instance_name should be tf-grafana-instance"
  }

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.docker_image == "grafana:10.2.2"
    error_message = "docker_image should be grafana:10.2.2"
  }

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.vpc_id == "vpc-r8n2q3mc"
    error_message = "vpc_id should be vpc-r8n2q3mc"
  }

  assert {
    condition     = one(tencentcloud_monitor_grafana_instance.example.subnet_ids) == "subnet-7vlrayo3"
    error_message = "subnet_ids should contain subnet-7vlrayo3"
  }

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.grafana_init_password == "MyGrafana123!"
    error_message = "grafana_init_password should be MyGrafana123!"
  }

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.enable_internet == true
    error_message = "enable_internet should be true"
  }

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.is_destroy == true
    error_message = "is_destroy should be true"
  }

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.auto_voucher == true
    error_message = "auto_voucher should be true"
  }

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.tags["created_by"] == "terraform"
    error_message = "tags.created_by should be terraform"
  }

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.instance_id == "grafana-lsm3x1xk"
    error_message = "instance_id should be grafana-lsm3x1xk"
  }

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.instance_status == 2
    error_message = "instance_status should be 2"
  }

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.root_url == "https://grafana-lsm3x1xk.c.gs.tencentcs.com"
    error_message = "root_url should match the overridden value"
  }

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.internet_url == "https://grafana-lsm3x1xk.c.gs.tencentcs.com"
    error_message = "internet_url should match the overridden value"
  }

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.internal_url == "http://10.0.0.5:8080"
    error_message = "internal_url should match the overridden value"
  }
}

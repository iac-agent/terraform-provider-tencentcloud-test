override_resource {
  target = tencentcloud_monitor_grafana_instance.example
  values = {
    instance_name   = "tf-grafana-instance"
    instance_id     = "grafana-lsm3x1xk"
    docker_image    = "grafana:10.2.2"
    vpc_id          = "vpc-r8n2q3mc"
    enable_internet = true
    instance_status = 2
    root_url        = "https://grafana-lsm3x1xk.c.gs.tencentcs.com"
  }
}

run "import_monitor_grafana_instance" {
  command = apply

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.instance_id == "grafana-lsm3x1xk"
    error_message = "instance_id should be grafana-lsm3x1xk after import"
  }

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.docker_image == "grafana:10.2.2"
    error_message = "docker_image should be grafana:10.2.2 after import"
  }

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.instance_name == "tf-grafana-instance"
    error_message = "instance_name should be tf-grafana-instance after import"
  }

  assert {
    condition     = tencentcloud_monitor_grafana_instance.example.root_url == "https://grafana-lsm3x1xk.c.gs.tencentcs.com"
    error_message = "root_url should match the overridden value after import"
  }
}

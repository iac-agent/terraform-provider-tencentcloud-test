override_resource {
  target = tencentcloud_fwm_strategy_order_config.configured
  values = {
    id              = "s-mock0001"
    strategy_id     = "s-mock0001"
    group_id        = "rg-mock0001"
    sequence        = 10
    receive_account = ["100000000001", "100000000002"]
    receive_group   = null
  }
}

override_resource {
  target = tencentcloud_fwm_strategy_order_config.adopted
  values = {
    id              = "s-mock0002"
    strategy_id     = "s-mock0002"
    group_id        = "rg-mock0002"
    sequence        = 20
    receive_account = ["200000000001"]
    receive_group   = ["ag-mock0001", "ag-mock0002"]
  }
}

run "create_configured_order_config" {
  command = apply

  assert {
    condition     = tencentcloud_fwm_strategy_order_config.configured.id == "s-mock0001" && tencentcloud_fwm_strategy_order_config.configured.strategy_id == "s-mock0001"
    error_message = "id should equal the strategy_id locator input"
  }

  assert {
    condition     = tencentcloud_fwm_strategy_order_config.configured.group_id == "rg-mock0001"
    error_message = "group_id should keep the configured value"
  }

  assert {
    condition     = tencentcloud_fwm_strategy_order_config.configured.sequence == 10
    error_message = "sequence should keep the configured priority value"
  }

  assert {
    condition     = length(tencentcloud_fwm_strategy_order_config.configured.receive_account) == 2 && contains(tencentcloud_fwm_strategy_order_config.configured.receive_account, "100000000001") && contains(tencentcloud_fwm_strategy_order_config.configured.receive_account, "100000000002")
    error_message = "receive_account should keep the two configured tenant uins"
  }

  assert {
    condition     = tencentcloud_fwm_strategy_order_config.configured.receive_group == null
    error_message = "receive_group was omitted so the state should keep it null"
  }
}

run "create_order_config_with_adopted_values" {
  command = apply

  assert {
    condition     = tencentcloud_fwm_strategy_order_config.adopted.id == "s-mock0002" && tencentcloud_fwm_strategy_order_config.adopted.strategy_id == "s-mock0002"
    error_message = "id should equal the strategy_id locator input"
  }

  assert {
    condition     = tencentcloud_fwm_strategy_order_config.adopted.group_id == "rg-mock0002"
    error_message = "omitted group_id should adopt the cloud-reported rule group id"
  }

  assert {
    condition     = tencentcloud_fwm_strategy_order_config.adopted.sequence == 20
    error_message = "omitted sequence should adopt the cloud-reported priority"
  }

  assert {
    condition     = length(tencentcloud_fwm_strategy_order_config.adopted.receive_account) == 1 && contains(tencentcloud_fwm_strategy_order_config.adopted.receive_account, "200000000001")
    error_message = "omitted receive_account should adopt the cloud-reported account receiver"
  }

  assert {
    condition     = length(tencentcloud_fwm_strategy_order_config.adopted.receive_group) == 2 && contains(tencentcloud_fwm_strategy_order_config.adopted.receive_group, "ag-mock0001") && contains(tencentcloud_fwm_strategy_order_config.adopted.receive_group, "ag-mock0002")
    error_message = "omitted receive_group should adopt the cloud-reported account group receivers"
  }
}

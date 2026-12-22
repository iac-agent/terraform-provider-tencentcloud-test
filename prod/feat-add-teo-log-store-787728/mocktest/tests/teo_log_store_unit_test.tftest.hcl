# Mock (apply + override_resource) tests for tencentcloud_teo_log_store.
# In override mode the provider's Create/Read/Update/Delete do not execute;
# all mocked values are self-invented placeholders and never bypass the
# assertions. The purpose is to verify the configuration is accepted by the
# provider and that outputs / references resolve.

override_resource {
  target = tencentcloud_teo_log_store.standard
  values = {
    id             = "mock-logstore-0001"
    zone_id        = "zone-mock0001"
    log_type       = "l7-access-logs"
    area           = "mainland"
    retention_days = 31
  }
}

override_resource {
  target = tencentcloud_teo_log_store.alternative
  values = {
    id             = "mock-logstore-0002"
    zone_id        = "zone-mock0002"
    log_type       = "web-attack"
    area           = "overseas"
    retention_days = 365
  }
}

run "create_log_store_standard" {
  command = apply

  assert {
    condition     = tencentcloud_teo_log_store.standard.id == "mock-logstore-0001" && output.standard_id == "mock-logstore-0001"
    error_message = "mocked LogStoreId should become the resource id and resolve through the output"
  }

  assert {
    condition     = tencentcloud_teo_log_store.standard.retention_days == 31 && output.standard_retention_days == 31
    error_message = "retention_days should keep the configured value in state and resolve through the output"
  }
}

run "create_log_store_alternative" {
  command = apply

  assert {
    condition     = tencentcloud_teo_log_store.alternative.id == "mock-logstore-0002" && output.alternative_id == "mock-logstore-0002"
    error_message = "alternative configuration should apply and its mocked id should resolve through the output"
  }

  assert {
    condition     = tencentcloud_teo_log_store.alternative.log_type == "web-attack" && tencentcloud_teo_log_store.alternative.area == "overseas" && tencentcloud_teo_log_store.alternative.retention_days == 365
    error_message = "alternative configuration attributes should keep their configured values in state"
  }
}

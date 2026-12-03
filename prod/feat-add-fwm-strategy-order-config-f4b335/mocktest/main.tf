provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Strategy order config with receivers declared in configuration — the write
# path keeps the configured values verbatim in the state.
resource "tencentcloud_fwm_strategy_order_config" "configured" {
  strategy_id     = "s-mock0001"
  group_id        = "rg-mock0001"
  sequence        = 10
  receive_account = ["100000000001", "100000000002"]
}

# Strategy order config without explicit receivers or priority — the omitted
# Optional+Computed values adopt the cloud-reported strategy data.
resource "tencentcloud_fwm_strategy_order_config" "adopted" {
  strategy_id = "s-mock0002"
}

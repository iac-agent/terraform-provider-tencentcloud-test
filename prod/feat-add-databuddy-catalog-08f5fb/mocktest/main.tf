provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full catalog: every Optional argument covered by CreateCatalog, including the
# nested auto_collect_config -> trigger_config object. Mock tests never call
# the real cloud API.
resource "tencentcloud_databuddy_catalog" "full" {
  workspace_id            = "ws-mock-0001"
  name                    = "tf-mock-catalog-full"
  type                    = "TABLE"
  comment                 = "mock catalog for agentflow mocktest"
  connection_id           = "conn-mock-0001"
  catalog_source          = "CONNECTION"
  connection_catalog_name = "mock_ext_catalog"

  auto_collect_config = {
    resource_group_id = "cr-mock-0001"
    trigger_config = {
      cycle_type          = "DAY_CYCLE"
      config_mode         = "COMMON"
      crontab_expression  = "0 0 2 * * ?"
      scheduler_time_zone = "Asia/Shanghai"
      hour                = 2
      minute              = 0
    }
  }
}

# Minimal catalog: only the three Required create arguments
# (name / type / workspace_id); every Optional attribute stays unset.
resource "tencentcloud_databuddy_catalog" "minimal" {
  workspace_id = "ws-mock-0002"
  name         = "tf-mock-catalog-minimal"
  type         = "MODEL"
}

output "full_catalog_id" {
  value = tencentcloud_databuddy_catalog.full.id
}

output "full_auto_collect_cycle_type" {
  value = tencentcloud_databuddy_catalog.full.auto_collect_config.trigger_config.cycle_type
}

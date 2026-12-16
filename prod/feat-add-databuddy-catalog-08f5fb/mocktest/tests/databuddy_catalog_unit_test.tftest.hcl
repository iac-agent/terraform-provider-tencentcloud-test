# Mock tests for tencentcloud_databuddy_catalog
# (CreateCatalog / GetCatalog / UpdateCatalog / DeleteCatalog, databuddy
# v20260715).
#
# override_resource supplies the state Terraform sees after the mocked
# CreateCatalog -> GetCatalog read-back. Values are self-consistent fake cloud
# values; the plan runs exercise the real provider schema (the only part of a
# mocktest that actually validates the provider), and the apply runs verify
# the configuration is accepted and references/outputs resolve.
#
# Required-argument negatives are verified outside `terraform test` because a
# missing Required argument is a Terraform core configuration error that
# `expect_failures` cannot capture; see negatives/ + run_negatives.sh and the
# neg_* entries in the stage result.

override_resource {
  target = tencentcloud_databuddy_catalog.full
  values = {
    id                      = "catalog-mock-0001"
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
        start_time          = null
        end_time            = null
        minute              = 0
        hour                = 2
        week_days           = null
        month_days          = null
      }
    }
  }
}

override_resource {
  target = tencentcloud_databuddy_catalog.minimal
  values = {
    id                      = "catalog-mock-0002"
    workspace_id            = "ws-mock-0002"
    name                    = "tf-mock-catalog-minimal"
    type                    = "MODEL"
    comment                 = null
    connection_id           = null
    catalog_source          = null
    connection_catalog_name = null
    auto_collect_config     = null
  }
}

# Plan-phase checks: the provider validates the configuration against the
# schema during plan, so these runs exercise the real schema acceptance
# (including the nested auto_collect_config / trigger_config attributes).
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_databuddy_catalog.full.workspace_id == "ws-mock-0001" && tencentcloud_databuddy_catalog.full.name == "tf-mock-catalog-full" && tencentcloud_databuddy_catalog.full.type == "TABLE"
    error_message = "required arguments workspace_id / name / type should be accepted by the schema"
  }

  assert {
    condition     = tencentcloud_databuddy_catalog.full.connection_id == "conn-mock-0001" && tencentcloud_databuddy_catalog.full.catalog_source == "CONNECTION" && tencentcloud_databuddy_catalog.full.connection_catalog_name == "mock_ext_catalog"
    error_message = "optional string arguments connection_id / catalog_source / connection_catalog_name should plan correctly"
  }

  assert {
    condition     = tencentcloud_databuddy_catalog.full.auto_collect_config.resource_group_id == "cr-mock-0001" && tencentcloud_databuddy_catalog.full.auto_collect_config.trigger_config.cycle_type == "DAY_CYCLE" && tencentcloud_databuddy_catalog.full.auto_collect_config.trigger_config.hour == 2 && tencentcloud_databuddy_catalog.full.auto_collect_config.trigger_config.minute == 0
    error_message = "nested auto_collect_config / trigger_config attributes should plan correctly"
  }
}

run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_databuddy_catalog.minimal.workspace_id == "ws-mock-0002" && tencentcloud_databuddy_catalog.minimal.name == "tf-mock-catalog-minimal" && tencentcloud_databuddy_catalog.minimal.type == "MODEL"
    error_message = "minimal config with only required arguments should pass plan"
  }

  assert {
    condition     = tencentcloud_databuddy_catalog.minimal.connection_id == null && tencentcloud_databuddy_catalog.minimal.catalog_source == null && tencentcloud_databuddy_catalog.minimal.auto_collect_config == null
    error_message = "unset optional arguments should stay null in the plan"
  }
}

# Apply+override runs: verify the configuration is accepted end to end, the
# mocked state is stored and references/outputs resolve.
run "apply_full_catalog" {
  command = apply

  assert {
    condition     = tencentcloud_databuddy_catalog.full.id == "catalog-mock-0001" && length(output.full_catalog_id) > 0
    error_message = "id should be the CatalogId returned by CreateCatalog and be exposed through the output reference"
  }

  assert {
    condition     = tencentcloud_databuddy_catalog.full.workspace_id == "ws-mock-0001" && tencentcloud_databuddy_catalog.full.name == "tf-mock-catalog-full" && tencentcloud_databuddy_catalog.full.type == "TABLE" && tencentcloud_databuddy_catalog.full.comment == "mock catalog for agentflow mocktest"
    error_message = "required arguments and comment should keep the configured values in state"
  }

  assert {
    condition     = tencentcloud_databuddy_catalog.full.connection_id == "conn-mock-0001" && tencentcloud_databuddy_catalog.full.catalog_source == "CONNECTION" && tencentcloud_databuddy_catalog.full.connection_catalog_name == "mock_ext_catalog"
    error_message = "connection related optional arguments should keep the configured values in state"
  }

  assert {
    condition     = tencentcloud_databuddy_catalog.full.auto_collect_config.resource_group_id == "cr-mock-0001" && output.full_auto_collect_cycle_type == "DAY_CYCLE" && tencentcloud_databuddy_catalog.full.auto_collect_config.trigger_config.scheduler_time_zone == "Asia/Shanghai"
    error_message = "nested auto_collect_config / trigger_config values should be persisted and resolvable via outputs"
  }
}

run "apply_minimal_catalog" {
  command = apply

  assert {
    condition     = tencentcloud_databuddy_catalog.minimal.id == "catalog-mock-0002"
    error_message = "minimal catalog should get the mocked CatalogId as id"
  }

  assert {
    condition     = tencentcloud_databuddy_catalog.minimal.workspace_id == "ws-mock-0002" && tencentcloud_databuddy_catalog.minimal.name == "tf-mock-catalog-minimal" && tencentcloud_databuddy_catalog.minimal.type == "MODEL" && tencentcloud_databuddy_catalog.minimal.comment == null && tencentcloud_databuddy_catalog.minimal.auto_collect_config == null
    error_message = "minimal catalog should keep required values and leave unset optional attributes null"
  }
}

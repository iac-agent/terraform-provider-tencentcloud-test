# Mock tests for tencentcloud_databuddy_analysis_space.
# override_resource supplies the state Terraform sees after the mocked
# CreateAnalysisSpace -> GetAnalysisSpace read-back. Values are self-consistent
# fake cloud values; assertions verify the schema mapping, that the configured
# values survive into state and that references resolve.

override_resource {
  target = tencentcloud_databuddy_analysis_space.full
  values = {
    id                  = "space-mock-0001"
    workspace_id        = "ws-mock-0001"
    analysis_space_id   = "space-mock-0001"
    name                = "tf-mock-analysis-space"
    description         = "mock analysis space for agentflow mocktest"
    resources = [
      {
        resource_type  = "TABLE"
        resource_id    = "catalog_m.schema_m.table_m"
        connection_id  = "conn-mock-0001"
        is_external    = true
        catalog_source = "METALAKE"
      },
      {
        resource_type  = "SEMANTIC_MODEL"
        resource_id    = "sm-mock-0002"
        connection_id  = null
        is_external    = null
        catalog_source = null
      },
    ]
    example_questions = [
      "What is the sales trend this month?",
      "List the top 10 customers by revenue.",
    ]
    space_type          = 1
    compute_resource_id = "cr-mock-0001"
    cluster_type        = "SPARK"
    homepage_image      = "https://cloudcache.tencent-cloud.com/qcloud/ui/static/We_Data/homepage.png"
    welcome_message     = "Welcome to the mock analysis space"
    avatar              = "https://cloudcache.tencent-cloud.com/qcloud/ui/static/We_Data/avatar.png"
    async_prepare       = true
    report_style        = "TRACEABLE"
  }
}

override_resource {
  target = tencentcloud_databuddy_analysis_space.minimal
  values = {
    id                  = "space-mock-0002"
    workspace_id        = "ws-mock-0002"
    analysis_space_id   = "space-mock-0002"
    name                = "tf-mock-analysis-space-min"
    description         = ""
    resources           = null
    example_questions   = null
    space_type          = 1
    compute_resource_id = null
    cluster_type        = null
    homepage_image      = null
    welcome_message     = null
    avatar              = null
    async_prepare       = null
    report_style        = null
  }
}

# Plan-phase checks: the provider validates the configuration against the
# schema during plan, so this exercises the real schema acceptance.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_databuddy_analysis_space.full.workspace_id == "ws-mock-0001" && tencentcloud_databuddy_analysis_space.full.name == "tf-mock-analysis-space"
    error_message = "required arguments workspace_id and name should be accepted by the schema"
  }

  assert {
    condition     = length(tencentcloud_databuddy_analysis_space.full.resources) == 2 && tencentcloud_databuddy_analysis_space.full.resources[0].resource_type == "TABLE" && tencentcloud_databuddy_analysis_space.full.resources[1].resource_id == "sm-mock-0002"
    error_message = "nested resources list with its required nested attributes should plan correctly"
  }

  assert {
    condition     = tencentcloud_databuddy_analysis_space.full.report_style == "TRACEABLE" && tencentcloud_databuddy_analysis_space.full.async_prepare == true && tencentcloud_databuddy_analysis_space.full.space_type == 1
    error_message = "optional typed attributes report_style, async_prepare and space_type should plan correctly"
  }
}

run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = tencentcloud_databuddy_analysis_space.minimal.workspace_id == "ws-mock-0002" && tencentcloud_databuddy_analysis_space.minimal.name == "tf-mock-analysis-space-min"
    error_message = "minimal config with only required arguments should pass plan"
  }
}

# Apply+override runs: verify the configuration is accepted end to end and the
# mocked state / references resolve.
run "apply_full_analysis_space" {
  command = apply

  assert {
    condition     = tencentcloud_databuddy_analysis_space.full.id == "space-mock-0001" && tencentcloud_databuddy_analysis_space.full.analysis_space_id == "space-mock-0001"
    error_message = "id and computed analysis_space_id should be the AnalysisSpaceId returned by CreateAnalysisSpace"
  }

  assert {
    condition     = tencentcloud_databuddy_analysis_space.full.workspace_id == "ws-mock-0001" && tencentcloud_databuddy_analysis_space.full.name == "tf-mock-analysis-space" && tencentcloud_databuddy_analysis_space.full.description == "mock analysis space for agentflow mocktest"
    error_message = "workspace_id, name and description should keep the configured values"
  }

  assert {
    condition     = tencentcloud_databuddy_analysis_space.full.resources[0].connection_id == "conn-mock-0001" && tencentcloud_databuddy_analysis_space.full.resources[0].is_external == true && tencentcloud_databuddy_analysis_space.full.resources[0].catalog_source == "METALAKE" && tencentcloud_databuddy_analysis_space.full.resources[1].resource_type == "SEMANTIC_MODEL"
    error_message = "bound resources nested attributes should be persisted in state"
  }

  assert {
    condition     = length(tencentcloud_databuddy_analysis_space.full.example_questions) == 2 && tencentcloud_databuddy_analysis_space.full.example_questions[0] == "What is the sales trend this month?"
    error_message = "example_questions should keep the configured ordered list"
  }

  assert {
    condition     = tencentcloud_databuddy_analysis_space.full.compute_resource_id == "cr-mock-0001" && tencentcloud_databuddy_analysis_space.full.cluster_type == "SPARK" && tencentcloud_databuddy_analysis_space.full.homepage_image == "https://cloudcache.tencent-cloud.com/qcloud/ui/static/We_Data/homepage.png" && tencentcloud_databuddy_analysis_space.full.welcome_message == "Welcome to the mock analysis space" && tencentcloud_databuddy_analysis_space.full.avatar == "https://cloudcache.tencent-cloud.com/qcloud/ui/static/We_Data/avatar.png"
    error_message = "compute_resource_id, cluster_type, homepage_image, welcome_message and avatar should keep the configured values"
  }

  assert {
    condition     = tencentcloud_databuddy_analysis_space.full.async_prepare == true && tencentcloud_databuddy_analysis_space.full.report_style == "TRACEABLE" && tencentcloud_databuddy_analysis_space.full.space_type == 1
    error_message = "async_prepare, report_style and space_type should keep the configured values"
  }
}

run "apply_minimal_analysis_space" {
  command = apply

  assert {
    condition     = tencentcloud_databuddy_analysis_space.minimal.id == "space-mock-0002" && tencentcloud_databuddy_analysis_space.minimal.analysis_space_id == "space-mock-0002"
    error_message = "minimal analysis space should get the mocked AnalysisSpaceId as id"
  }

  assert {
    condition     = tencentcloud_databuddy_analysis_space.minimal.workspace_id == "ws-mock-0002" && tencentcloud_databuddy_analysis_space.minimal.name == "tf-mock-analysis-space-min" && tencentcloud_databuddy_analysis_space.minimal.description == "" && tencentcloud_databuddy_analysis_space.minimal.resources == null && tencentcloud_databuddy_analysis_space.minimal.example_questions == null && tencentcloud_databuddy_analysis_space.minimal.report_style == null
    error_message = "unset optional attributes should stay unset in state while required ones keep configured values"
  }
}

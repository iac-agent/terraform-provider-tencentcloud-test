# Mock tests for tencentcloud_databuddy_analysis_space
# (CreateAnalysisSpace / GetAnalysisSpace / UpdateAnalysisSpace /
# DeleteAnalysisSpace, databuddy v20260715).
#
# Schema-level plan runs exercise the provider schema: every optional
# attribute of the "full" resource must be accepted, and the "minimal"
# resource (Required-only) must plan cleanly. The apply run mocks the
# analysis space id returned by CreateAnalysisSpace via override_resource.

run "plan_full_config" {
  command = plan

  assert {
    condition     = resource.tencentcloud_databuddy_analysis_space.full.name == "tf-mock-full-space"
    error_message = "full configuration should be accepted by the provider schema at plan time"
  }

  assert {
    condition     = length(resource.tencentcloud_databuddy_analysis_space.full.resources) == 1
    error_message = "nested resources list should parse with exactly one item"
  }

  assert {
    condition     = resource.tencentcloud_databuddy_analysis_space.full.resources[0].resource_type == "TABLE"
    error_message = "nested resources[0].resource_type should be readable in the plan"
  }
}

run "plan_minimal_config" {
  command = plan

  assert {
    condition     = resource.tencentcloud_databuddy_analysis_space.minimal.workspace_id == "ws-mock-1001"
    error_message = "minimal (Required-only) configuration should plan successfully"
  }
}

# Mock the create/read-back of the minimal resource: the analysis space id
# returned by CreateAnalysisSpace becomes the resource `id`. The apply run
# verifies the configuration is accepted by the provider and that references
# resolve after apply (provider Create/Read do not execute under override).
override_resource {
  target = resource.tencentcloud_databuddy_analysis_space.full
  values = {
    id                 = "as-1a2b3c4d"
    workspace_id       = "ws-mock-1001"
    name               = "tf-mock-full-space"
    description        = "mock test analysis space"
    resources = [{
      resource_type  = "TABLE"
      resource_id    = "catalog_m.schema_d.table_t"
      connection_id  = "conn-mock-1"
      is_external    = false
      catalog_source = "METALAKE"
    }]
    example_questions   = ["q1", "q2"]
    space_type          = 1
    compute_resource_id = "cr-mock-2002"
    cluster_type        = "SPARK"
    homepage_image      = "https://example.com/banner.png"
    welcome_message     = "welcome"
    avatar              = "https://example.com/avatar.png"
    show_sql            = 1
    async_prepare       = false
    report_style        = "TRACEABLE"
  }
}

override_resource {
  target = resource.tencentcloud_databuddy_analysis_space.minimal
  values = {
    id          = "as-9f8e7d6c"
    workspace_id = "ws-mock-1001"
    name        = "tf-mock-minimal-space"
  }
}

run "apply_mock_create" {
  command = apply

  assert {
    condition     = resource.tencentcloud_databuddy_analysis_space.minimal.id != ""
    error_message = "resource id should be non-empty after apply"
  }

  assert {
    condition     = resource.tencentcloud_databuddy_analysis_space.minimal.id == "as-9f8e7d6c"
    error_message = "resource id should be the mocked AnalysisSpaceId"
  }

  assert {
    condition     = resource.tencentcloud_databuddy_analysis_space.minimal.workspace_id == "ws-mock-1001"
    error_message = "workspace_id should stay consistent with the configuration after apply"
  }
}

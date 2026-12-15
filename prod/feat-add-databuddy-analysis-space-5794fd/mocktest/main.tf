provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full analysis space: every Optional argument covered by
# CreateAnalysisSpace / UpdateAnalysisSpace, including a two-item bound
# resources list exercising the nested attributes. Mock tests never call the
# real cloud API.
resource "tencentcloud_databuddy_analysis_space" "full" {
  workspace_id = "ws-mock-0001"
  name         = "tf-mock-analysis-space"

  description = "mock analysis space for agentflow mocktest"

  resources = [
    {
      resource_type  = "TABLE"
      resource_id    = "catalog_m.schema_m.table_m"
      connection_id  = "conn-mock-0001"
      is_external    = true
      catalog_source = "METALAKE"
    },
    {
      resource_type = "SEMANTIC_MODEL"
      resource_id   = "sm-mock-0002"
    },
  ]

  example_questions = [
    "What is the sales trend this month?",
    "List the top 10 customers by revenue.",
  ]

  space_type          = 1
  compute_resource_id = "cr-mock-0001"
  cluster_type         = "SPARK"
  homepage_image       = "https://cloudcache.tencent-cloud.com/qcloud/ui/static/We_Data/homepage.png"
  welcome_message      = "Welcome to the mock analysis space"
  avatar               = "https://cloudcache.tencent-cloud.com/qcloud/ui/static/We_Data/avatar.png"
  async_prepare        = true
  report_style         = "TRACEABLE"
}

# Minimal analysis space: only the required create arguments
# (workspace_id + name); every other attribute stays unset.
resource "tencentcloud_databuddy_analysis_space" "minimal" {
  workspace_id = "ws-mock-0002"
  name         = "tf-mock-analysis-space-min"
}

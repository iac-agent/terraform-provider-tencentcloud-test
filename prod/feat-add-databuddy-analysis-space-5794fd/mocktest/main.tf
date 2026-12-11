provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Resource A ("full"): every optional attribute of
# tencentcloud_databuddy_analysis_space is configured, covering the nested
# `resources` list (all five sub-attributes). Used by the schema-level plan
# runs: if the provider schema rejects any attribute name or type, the plan
# fails.
resource "tencentcloud_databuddy_analysis_space" "full" {
  workspace_id        = "ws-mock-1001"
  name                = "tf-mock-full-space"
  description         = "mock test analysis space"
  resources = [{
    resource_type  = "TABLE"
    resource_id    = "catalog_m.schema_d.table_t"
    connection_id  = "conn-mock-1"
    is_external    = false
    catalog_source = "METALAKE"
  }]
  example_questions    = ["q1", "q2"]
  space_type           = 1
  compute_resource_id  = "cr-mock-2002"
  cluster_type         = "SPARK"
  homepage_image       = "https://example.com/banner.png"
  welcome_message      = "welcome"
  avatar               = "https://example.com/avatar.png"
  show_sql             = 1
  async_prepare        = false
  report_style         = "TRACEABLE"
}

# Resource B ("minimal"): only the two Required attributes (workspace_id,
# name). All Optional attributes are omitted; the plan run verifies the
# provider accepts the minimal configuration, and the apply run mocks the
# CreateAnalysisSpace id via override_resource.
resource "tencentcloud_databuddy_analysis_space" "minimal" {
  workspace_id = "ws-mock-1001"
  name        = "tf-mock-minimal-space"
}

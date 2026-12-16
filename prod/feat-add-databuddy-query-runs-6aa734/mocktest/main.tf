provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_databuddy_query_runs queries the run records of a DataBuddy SQL
# query (ListQueryRuns, databuddy v20260715).
# Required arguments: query_id, workspace_id.
# Optional arguments: end_time, run_ids, start_time, version_id.
# Mock tests never reach the real cloud API.

# Full query: every documented Optional argument is set.
data "tencentcloud_databuddy_query_runs" "full" {
  query_id     = "831897538112569344"
  workspace_id = "17697410068842890"
  version_id   = "ver-mock-0001"
  start_time   = 1700000000000
  end_time     = 1702592000000
  run_ids      = ["run-mock-0001", "run-mock-0002"]
}

# Minimal query: only the two Required arguments are set.
data "tencentcloud_databuddy_query_runs" "minimal" {
  query_id     = "831897538112569345"
  workspace_id = "17697410068842891"
}

output "full_id" {
  value = data.tencentcloud_databuddy_query_runs.full.id
}

output "minimal_id" {
  value = data.tencentcloud_databuddy_query_runs.minimal.id
}

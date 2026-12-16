provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_databuddy_query_runs is a read-only data source backed by
# ListQueryRuns (databuddy v20260715).
#   read -> ListQueryRuns(WorkspaceId, QueryId, optional RunIds / VersionId /
#                         StartTime / EndTime, paging handled by the service)
# Both blocks below only query the real cloud; nothing is created, so
# `terraform test` leaves no residue behind in the account.

# Minimal query: only the two Required arguments (query_id, workspace_id).
data "tencentcloud_databuddy_query_runs" "minimal" {
  query_id     = var.query_id
  workspace_id = var.workspace_id
}

# Full query: the two Required arguments plus the Optional filtering
# arguments that do not require extra cloud objects: a wide time window
# around "now" and run_ids fed from the minimal query is not possible in the
# same apply, so only the time window is set here.
data "tencentcloud_databuddy_query_runs" "windowed" {
  query_id     = var.query_id
  workspace_id = var.workspace_id
  start_time   = 1700000000000
  end_time     = 4102444800000
}

output "minimal_id" {
  value = data.tencentcloud_databuddy_query_runs.minimal.id
}

output "windowed_id" {
  value = data.tencentcloud_databuddy_query_runs.windowed.id
}

# Online tests for the tencentcloud_databuddy_query_runs data source
# (ListQueryRuns, databuddy v20260715).
#
# No override_data / mock values: every run block applies the data source
# against the real cloud API and asserts the actual ListQueryRuns response.
# The data source is read-only, so `terraform test` creates nothing and leaves
# no residue behind.
#
# Run block 1 queries with only the Required arguments (query_id,
# workspace_id); run block 2 re-reads the same query with the Optional time
# window (start_time / end_time) set, covering the Optional-input path.

run "query_query_runs_minimal" {
  command = apply

  # --- identity of the read ---
  assert {
    condition     = data.tencentcloud_databuddy_query_runs.minimal.id != ""
    error_message = "data source id should be a non-empty random token, got: ${data.tencentcloud_databuddy_query_runs.minimal.id}"
  }

  # --- required inputs are kept in state ---
  assert {
    condition     = data.tencentcloud_databuddy_query_runs.minimal.query_id == var.query_id
    error_message = "query_id should keep the configured SQL query id, got: ${data.tencentcloud_databuddy_query_runs.minimal.query_id}"
  }

  assert {
    condition     = data.tencentcloud_databuddy_query_runs.minimal.workspace_id == var.workspace_id
    error_message = "workspace_id should keep the configured workspace id, got: ${data.tencentcloud_databuddy_query_runs.minimal.workspace_id}"
  }

  # --- optional inputs left unset stay null ---
  assert {
    condition     = data.tencentcloud_databuddy_query_runs.minimal.start_time == null && data.tencentcloud_databuddy_query_runs.minimal.end_time == null
    error_message = "start_time / end_time should stay null when not configured"
  }

  # --- every run record returned by the cloud is well-formed and belongs to
  # --- the queried SQL query ---
  assert {
    condition     = alltrue([for r in data.tencentcloud_databuddy_query_runs.minimal.items : r.run_id != null && r.run_id != ""])
    error_message = "each run record should carry a non-empty run_id"
  }

  assert {
    condition     = alltrue([for r in data.tencentcloud_databuddy_query_runs.minimal.items : r.query_id == var.query_id])
    error_message = "each run record should belong to the configured query_id ${var.query_id}"
  }

  assert {
    condition     = alltrue([for r in data.tencentcloud_databuddy_query_runs.minimal.items : r.status == null || contains(["FAILED", "RUNNING"], r.status)])
    error_message = "each run record status should be one of the documented values FAILED / RUNNING"
  }

  assert {
    condition     = alltrue([for r in data.tencentcloud_databuddy_query_runs.minimal.items : length(r.executions) == 0 || alltrue([for e in r.executions : e.status == null || e.status != ""])])
    error_message = "each sub-query execution should expose its mapped attributes"
  }

  # --- outputs mirror the data source ids ---
  assert {
    condition     = output.minimal_id == data.tencentcloud_databuddy_query_runs.minimal.id
    error_message = "the minimal_id output should expose the data source id"
  }
}

run "query_query_runs_with_time_window" {
  command = apply

  # --- identity of the read ---
  assert {
    condition     = data.tencentcloud_databuddy_query_runs.windowed.id != ""
    error_message = "data source id should be a non-empty random token, got: ${data.tencentcloud_databuddy_query_runs.windowed.id}"
  }

  # --- required and optional inputs are kept in state ---
  assert {
    condition     = data.tencentcloud_databuddy_query_runs.windowed.query_id == var.query_id && data.tencentcloud_databuddy_query_runs.windowed.workspace_id == var.workspace_id
    error_message = "query_id / workspace_id should keep the configured values"
  }

  assert {
    condition     = data.tencentcloud_databuddy_query_runs.windowed.start_time == 1700000000000 && data.tencentcloud_databuddy_query_runs.windowed.end_time == 4102444800000
    error_message = "start_time / end_time should keep the configured millisecond timestamps, got: ${data.tencentcloud_databuddy_query_runs.windowed.start_time} / ${data.tencentcloud_databuddy_query_runs.windowed.end_time}"
  }

  # --- the renewed read still returns well-formed run records ---
  assert {
    condition     = alltrue([for r in data.tencentcloud_databuddy_query_runs.windowed.items : r.run_id != null && r.run_id != "" && r.query_id == var.query_id])
    error_message = "each run record returned for the time window should carry a non-empty run_id and belong to query_id ${var.query_id}"
  }

  assert {
    condition     = alltrue([for r in data.tencentcloud_databuddy_query_runs.windowed.items : r.status == null || contains(["FAILED", "RUNNING"], r.status)])
    error_message = "each run record status should be one of the documented values FAILED / RUNNING"
  }

  assert {
    condition     = output.windowed_id == data.tencentcloud_databuddy_query_runs.windowed.id
    error_message = "the windowed_id output should expose the data source id"
  }
}

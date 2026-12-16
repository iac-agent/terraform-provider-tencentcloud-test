# Mock tests for the tencentcloud_databuddy_query_runs data source
# (ListQueryRuns, databuddy v20260715).
#
# Schema attributes per the authoritative resource data:
#   query_id     string Required
#   workspace_id string Required
#   end_time     int    Optional
#   run_ids      list   Optional
#   start_time   int    Optional
#   version_id   string Optional
#   id           string Computed  (random token from fwHelper.BuildToken())
#   items        list of objects Computed (run records)
#
# Terraform's override_data cannot build a list-of-object value for a framework
# ListNestedAttribute (it always yields a tuple and fails with "expected object
# type, found tuple", and function calls such as tolist() are not allowed in
# override values), so items is not mocked explicitly and stays an empty list.
# The scalar attributes (id and the query inputs) are asserted directly; the
# items element mapping is covered by Go unit tests in the provider repository.

override_data {
  target = data.tencentcloud_databuddy_query_runs.full
  values = {
    id           = "mock-query-runs-full"
    query_id     = "831897538112569344"
    workspace_id = "17697410068842890"
    version_id   = "ver-mock-0001"
    start_time   = 1700000000000
    end_time     = 1702592000000
    run_ids      = ["run-mock-0001", "run-mock-0002"]
  }
}

override_data {
  target = data.tencentcloud_databuddy_query_runs.minimal
  values = {
    id           = "mock-query-runs-minimal"
    query_id     = "831897538112569345"
    workspace_id = "17697410068842891"
  }
}

# Plan-phase schema check: provider validates the configuration against the
# schema during plan, so this exercises real schema acceptance.
run "plan_full_configuration" {
  command = plan

  assert {
    condition     = data.tencentcloud_databuddy_query_runs.full.query_id == "831897538112569344" && data.tencentcloud_databuddy_query_runs.full.workspace_id == "17697410068842890"
    error_message = "required arguments query_id and workspace_id should be accepted by the schema"
  }

  assert {
    condition     = data.tencentcloud_databuddy_query_runs.full.version_id == "ver-mock-0001" && data.tencentcloud_databuddy_query_runs.full.start_time == 1700000000000 && data.tencentcloud_databuddy_query_runs.full.end_time == 1702592000000 && data.tencentcloud_databuddy_query_runs.full.run_ids == tolist(["run-mock-0001", "run-mock-0002"])
    error_message = "optional typed arguments version_id / start_time / end_time / run_ids should plan correctly"
  }
}

# Optional arguments omitted: the two Required arguments alone must pass plan.
run "plan_minimal_configuration" {
  command = plan

  assert {
    condition     = data.tencentcloud_databuddy_query_runs.minimal.query_id == "831897538112569345" && data.tencentcloud_databuddy_query_runs.minimal.workspace_id == "17697410068842891"
    error_message = "minimal config with only required arguments should pass plan"
  }
}

run "apply_full_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_databuddy_query_runs.full.id == "mock-query-runs-full" && data.tencentcloud_databuddy_query_runs.full.id != ""
    error_message = "data source id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_databuddy_query_runs.full.query_id == "831897538112569344" && data.tencentcloud_databuddy_query_runs.full.workspace_id == "17697410068842890" && data.tencentcloud_databuddy_query_runs.full.version_id == "ver-mock-0001"
    error_message = "query_id / workspace_id / version_id should keep the configured query conditions"
  }

  assert {
    condition     = data.tencentcloud_databuddy_query_runs.full.start_time == 1700000000000 && data.tencentcloud_databuddy_query_runs.full.end_time == 1702592000000 && data.tencentcloud_databuddy_query_runs.full.run_ids == tolist(["run-mock-0001", "run-mock-0002"])
    error_message = "start_time / end_time / run_ids should keep the configured values"
  }

  assert {
    condition     = length(data.tencentcloud_databuddy_query_runs.full.items) == 0
    error_message = "items should be an empty list under override_data (list-of-object not mockable)"
  }
}

run "apply_minimal_query" {
  command = apply

  assert {
    condition     = data.tencentcloud_databuddy_query_runs.minimal.id == "mock-query-runs-minimal" && data.tencentcloud_databuddy_query_runs.minimal.id != ""
    error_message = "minimal data source id should be the mocked token"
  }

  assert {
    condition     = data.tencentcloud_databuddy_query_runs.minimal.version_id == null && data.tencentcloud_databuddy_query_runs.minimal.start_time == null && data.tencentcloud_databuddy_query_runs.minimal.end_time == null && data.tencentcloud_databuddy_query_runs.minimal.run_ids == null
    error_message = "omitted optional attributes should stay null in state while required ones keep configured values"
  }

  assert {
    condition     = length(data.tencentcloud_databuddy_query_runs.minimal.items) == 0
    error_message = "minimal items should be an empty list under override_data"
  }
}

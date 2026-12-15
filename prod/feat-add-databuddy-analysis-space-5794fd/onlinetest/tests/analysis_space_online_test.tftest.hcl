# Online test for tencentcloud_databuddy_analysis_space
# (CreateAnalysisSpace / GetAnalysisSpace / UpdateAnalysisSpace /
# DeleteAnalysisSpace, databuddy v20260715).
#
# `terraform test` runs against the real cloud: no mock override here, every
# assert checks values returned by the cloud. The analysis space is created
# by this run only and destroyed at the end of the test (no residue).

run "apply_create_analysis_space" {
  command = apply

  # --- identity: the cloud-returned AnalysisSpaceId becomes the resource id ---
  assert {
    condition     = tencentcloud_databuddy_analysis_space.example.id != null && tencentcloud_databuddy_analysis_space.example.id != ""
    error_message = "analysis space id should be a non-empty cloud id, got: ${tencentcloud_databuddy_analysis_space.example.id}"
  }

  # --- the cloud-returned AnalysisSpaceId is exposed as analysis_space_id ---
  assert {
    condition     = tencentcloud_databuddy_analysis_space.example.analysis_space_id != null && tencentcloud_databuddy_analysis_space.example.analysis_space_id != ""
    error_message = "analysis_space_id should be a non-empty cloud id, got: ${tencentcloud_databuddy_analysis_space.example.analysis_space_id}"
  }

  assert {
    condition     = tencentcloud_databuddy_analysis_space.example.id == "${var.workspace_id}#${tencentcloud_databuddy_analysis_space.example.analysis_space_id}"
    error_message = "id should be the composite workspace_id#analysis_space_id, got: ${tencentcloud_databuddy_analysis_space.example.id}"
  }

  # --- required fields read back consistent with the configuration ---
  assert {
    condition     = tencentcloud_databuddy_analysis_space.example.workspace_id == var.workspace_id
    error_message = "workspace_id should stay consistent with the configuration, got: ${tencentcloud_databuddy_analysis_space.example.workspace_id}"
  }

  assert {
    condition     = tencentcloud_databuddy_analysis_space.example.name == local.name
    error_message = "name should be ${local.name}, got: ${tencentcloud_databuddy_analysis_space.example.name}"
  }

  assert {
    condition     = tencentcloud_databuddy_analysis_space.example.description == var.description
    error_message = "description should be ${var.description}, got: ${tencentcloud_databuddy_analysis_space.example.description}"
  }

  # --- optional changed fields read back consistent with the configuration ---
  assert {
    condition = (
      length(tencentcloud_databuddy_analysis_space.example.example_questions) == length(var.example_questions) &&
      alltrue([for i, q in tencentcloud_databuddy_analysis_space.example.example_questions : q == var.example_questions[i]])
    )
    error_message = "example_questions should be ${jsonencode(var.example_questions)}, got: ${jsonencode(tencentcloud_databuddy_analysis_space.example.example_questions)}"
  }

  assert {
    condition     = tencentcloud_databuddy_analysis_space.example.report_style == "TRACEABLE"
    error_message = "report_style should stay TRACEABLE as configured, got: ${tencentcloud_databuddy_analysis_space.example.report_style}"
  }
}

# Second run shares the state of the first one: only the description changes
# (an Optional, non-ForceNew, update-covered attribute), which triggers
# UpdateAnalysisSpace instead of a destroy/recreate. The update API sends
# example_questions back with full-coverage semantics, so the list must
# survive the update unchanged.
run "apply_update_analysis_space" {
  command = apply

  variables {
    description = "tf-agentflow online test analysis space (updated)"
  }

  assert {
    condition     = tencentcloud_databuddy_analysis_space.example.id != null && tencentcloud_databuddy_analysis_space.example.id != ""
    error_message = "analysis space id should stay non-empty after update, got: ${tencentcloud_databuddy_analysis_space.example.id}"
  }

  assert {
    condition     = tencentcloud_databuddy_analysis_space.example.name == local.name
    error_message = "name must stay ${local.name} after the update, got: ${tencentcloud_databuddy_analysis_space.example.name}"
  }

  assert {
    condition     = tencentcloud_databuddy_analysis_space.example.description == "tf-agentflow online test analysis space (updated)"
    error_message = "description should read back the updated value, got: ${tencentcloud_databuddy_analysis_space.example.description}"
  }

  assert {
    condition = (
      length(tencentcloud_databuddy_analysis_space.example.example_questions) == length(var.example_questions) &&
      alltrue([for i, q in tencentcloud_databuddy_analysis_space.example.example_questions : q == var.example_questions[i]])
    )
    error_message = "example_questions must survive the update unchanged, got: ${jsonencode(tencentcloud_databuddy_analysis_space.example.example_questions)}"
  }
}

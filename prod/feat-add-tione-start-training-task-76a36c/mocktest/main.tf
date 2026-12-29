provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# ---------------------------------------------------------------------------
# tencentcloud_tione_start_training_task (config resource)
#   write : StartTrainingTask (status = RUNNING) / StopTrainingTask (status = STOPPED)
#   poll  : DescribeTrainingTask (TrainingTaskDetail.Status)
#   read  : DescribeTrainingTask (Id [+ TiProjectId])
#
# Authoritative shape (IACP interface tree + provider schema):
#   training_task_id string Required, RequiresReplace  -> Id (locator, state id)
#   status           string Required                   -> desired status, OneOf RUNNING / STOPPED
#   ti_project_id    string Optional                   -> TiProjectId
#   task_status      string Computed                   <- TrainingTaskDetail.Status
#   id               string Computed                   == training_task_id
#   timeouts         block  Optional (create / update)
#
# Mock mode never executes Create/Read/Update (override_resource replaces the
# resource result), so the value of these runs is the part Terraform checks
# against the real provider schema at plan time plus the reference / output
# resolution.
# ---------------------------------------------------------------------------

# Start a task in a non-default workspace.
resource "tencentcloud_tione_start_training_task" "start" {
  training_task_id = var.training_task_id
  ti_project_id    = "prj-mock-0001"
  status           = "RUNNING"

  timeouts {
    create = "45m"
    update = "30m"
  }
}

# Minimal configuration: only the two Required arguments.
resource "tencentcloud_tione_start_training_task" "stop_minimal" {
  training_task_id = "train-mock-0002"
  status           = "STOPPED"
}

output "start_id" {
  value = tencentcloud_tione_start_training_task.start.id
}

output "start_task_status" {
  value = tencentcloud_tione_start_training_task.start.task_status
}

output "stop_id" {
  value = tencentcloud_tione_start_training_task.stop_minimal.id
}

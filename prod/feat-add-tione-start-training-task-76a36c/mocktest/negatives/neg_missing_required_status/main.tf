provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `status` is a Required argument of
# tencentcloud_tione_start_training_task (desired status driving
# StartTrainingTask / StopTrainingTask, Required in the provider schema).
#
# Expected: non-zero exit from `terraform validate` with "Missing required argument".
resource "tencentcloud_tione_start_training_task" "neg" {
  training_task_id = "train-mock-0002"
  # status intentionally omitted.

}

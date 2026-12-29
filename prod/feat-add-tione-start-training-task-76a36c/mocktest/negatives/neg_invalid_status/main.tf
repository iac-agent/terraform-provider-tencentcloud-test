provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative validator case: `status` only accepts RUNNING / STOPPED
# (stringvalidator.OneOf in the provider schema).
#
# Expected: non-zero exit from `terraform validate` with "value must be one of".
resource "tencentcloud_tione_start_training_task" "neg" {
  training_task_id = "train-mock-0003"
  status           = "PAUSED"

}

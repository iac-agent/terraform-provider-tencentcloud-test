provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `training_task_id` is a Required argument of
# tencentcloud_tione_start_training_task (DescribeTrainingTask.Id, Required in
# the authoritative data).
#
# A missing Required argument is a Terraform core configuration error that
# `expect_failures` cannot capture, so it is verified from the command line:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
resource "tencentcloud_tione_start_training_task" "neg" {
  # training_task_id intentionally omitted.
  status = "RUNNING"

}

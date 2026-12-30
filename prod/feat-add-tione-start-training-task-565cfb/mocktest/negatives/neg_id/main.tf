provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `id` is a Required argument of
# tencentcloud_tione_start_training_task (StartTrainingTask.Id, Required).
#
# Verified from the command line because a missing Required argument is a
# Terraform core configuration error that `expect_failures` cannot capture:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
action "tencentcloud_tione_start_training_task" "neg_id" {
  config {
    # id intentionally omitted.
    ti_project_id = "ti-project-neg-0001"
  }
}

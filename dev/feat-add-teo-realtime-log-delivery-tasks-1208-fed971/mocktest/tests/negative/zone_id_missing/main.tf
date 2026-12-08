# Negative schema case: `zone_id` is the only Required argument of
# tencentcloud_teo_realtime_log_delivery_tasks_1208.
#
# A missing Required argument is a Terraform core configuration error, not a
# checkable assertion, so it cannot be expressed as a `run` block with
# `expect_failures`. It is verified from the command line instead:
#
#   cd <caseDir>/tests/negative/zone_id_missing \
#     && terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins \
#     && terraform validate
#
# Expected: non-zero exit code and an error containing
# "Missing required argument" / The argument "zone_id" is required.
terraform {
  required_version = ">= 1.7.0"

  required_providers {
    tencentcloud = {
      source  = "registry.terraform.io/tencentcloudstack/tencentcloud"
      version = "0.0.1-beta.agentflow.iacpaf-Py130ANhfG"
    }
  }
}

provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

data "tencentcloud_teo_realtime_log_delivery_tasks_1208" "neg_zone_id" {
  # zone_id intentionally omitted.
  filters = [
    {
      name   = "task-type"
      values = ["cls"]
      fuzzy  = false
    }
  ]
}

# Negative schema case: in the authoritative interface tree (Read.
# DescribeHealthCheckTemplates -> Filters) each filter object has two Required
# children, Name (name) and Values (values).
#
# Verified from the command line because a missing Required attribute is a
# Terraform core configuration error that `expect_failures` cannot capture:
#
#   cd <caseDir>/negatives/neg_filters_values \
#     && terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins \
#     && terraform validate
#
# Expected: non-zero exit code and an error containing
# 'attribute "values" is required'.
provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

data "tencentcloud_alb_health_check_templates" "neg" {
  filters = [
    {
      name = "HealthCheckTemplateName"
      # values intentionally omitted (Required in the authoritative data).
    },
  ]
}

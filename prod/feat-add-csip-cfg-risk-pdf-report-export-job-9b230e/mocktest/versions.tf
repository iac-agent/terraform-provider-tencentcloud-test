terraform {
  # Action blocks require HashiCorp Terraform 1.14+.
  required_version = ">= 1.14.0"

  required_providers {
    tencentcloud = {
      source  = "registry.terraform.io/tencentcloudstack/tencentcloud"
      version = "0.0.1-beta.agentflow.iacpaf-Rv2mpT40Cu"
    }
  }
}

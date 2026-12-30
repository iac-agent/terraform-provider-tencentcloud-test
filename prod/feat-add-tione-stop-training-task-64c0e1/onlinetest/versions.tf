terraform {
  # Action blocks (and lifecycle.action_trigger) require Terraform 1.14+.
  required_version = ">= 1.14.0"

  required_providers {
    tencentcloud = {
      source  = "registry.terraform.io/tencentcloudstack/tencentcloud"
      version = "0.0.1-beta.agentflow.iacpaf-36nblcTk3e"
    }
  }
}

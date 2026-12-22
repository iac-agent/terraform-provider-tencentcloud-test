variable "region" {
  description = "Tencent Cloud region of the dependency etcd instance (CETCD v20220325 must be available there). Defaults to ap-guangzhou; change it only together with the dependency instance_id."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (injected at execution time; never committed)."
  type        = string
  default     = null
  sensitive   = true
}

variable "secret_key" {
  description = "Tencent Cloud secret key (injected at execution time; never committed)."
  type        = string
  default     = null
  sensitive   = true
}

# --- dependency id (filled in the "01 执行前置" form, injected as TF_VAR_instance_id) ---

variable "instance_id" {
  description = "ID of an existing CETCD (Cloud Native etcd) instance (format etcd-xxxxxxxx) owned by the execution credentials, used as the lookup key of DescribeEtcdCredentials. This provider build manages no etcd instance resource, so the instance cannot be self-created by the test and must be filled in the dependency form."
  type        = string
  default     = ""
}

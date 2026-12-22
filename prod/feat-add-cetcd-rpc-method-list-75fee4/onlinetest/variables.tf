variable "region" {
  description = "Tencent Cloud region of the dependency etcd instance (e.g. ap-guangzhou). Change it only together with the dependency ids."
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

# --- dependency ids (filled in the "01 执行前置" form, injected as TF_VAR_*) ---

variable "instance_id" {
  description = "ID of an existing cetcd etcd instance (format etcd-xxxxxxxx) owned by the execution credentials. DescribeRPCMethodList requires it; this provider build exposes no etcd instance resource, so the test cannot self-create it."
  type        = string
  default     = ""
}

variable "pod_name" {
  description = "Name of a pod of the dependency etcd instance (e.g. etcd-xxxxxxxx-etcd-0). DescribeRPCMethodList requires it to locate the pod whose gRPC method list is queried; it cannot be self-created by the test."
  type        = string
  default     = ""
}

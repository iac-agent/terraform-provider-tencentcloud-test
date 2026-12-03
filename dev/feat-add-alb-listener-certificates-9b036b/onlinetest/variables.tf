variable "region" {
  description = "Tencent Cloud region where the ALB listener lives, e.g. ap-guangzhou. The DescribeListenerCertificates API (alb v2025-10-30) must be available in this region."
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

variable "load_balancer_id" {
  description = "ID of the ALB load balancer to query, in the format alb- followed by 8 alphanumeric characters (e.g. alb-abcdef12). Read-only: the instance is never modified."
  type        = string
}

variable "listener_id" {
  description = "ID of the ALB listener whose certificate bindings are queried, in the format lst- followed by 8 alphanumeric characters (e.g. lst-abcdef12). Must belong to var.load_balancer_id. Read-only: the listener is never modified."
  type        = string
}

variable "svr_certificate_id" {
  description = "ID of a server (SVR) certificate that is already bound to the listener (e.g. a certificate id returned by a prior DescribeListenerCertificates call). Used to verify that the returned certificates contain the expected binding; the certificate is never modified or deleted."
  type        = string
}

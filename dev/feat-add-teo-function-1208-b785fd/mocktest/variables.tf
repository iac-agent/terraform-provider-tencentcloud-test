variable "region" {
  description = "Tencent Cloud region (placeholder; mock tests do not call the cloud API)."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (placeholder; mock tests do not call the cloud API)."
  type        = string
  default     = "tf-test-placeholder"
}

variable "secret_key" {
  description = "Tencent Cloud secret key (placeholder; mock tests do not call the cloud API)."
  type        = string
  default     = "tf-test-placeholder"
  sensitive   = true
}

variable "zone_id" {
  description = "TEO site id used by the mock test."
  type        = string
  default     = "zone-mock1208"
}

variable "function_name" {
  description = "Edge function name used by the mock test."
  type        = string
  default     = "tf-mock-fn"
}

variable "function_content" {
  description = "Edge function content used by the mock test."
  type        = string
  default     = "addEventListener('fetch', event => { event.respondWith(new Response('hello mock')) })"
}

variable "function_remark" {
  description = "Edge function remark used by the mock test."
  type        = string
  default     = "created by mock test"
}

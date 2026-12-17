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
  description = "Site (zone) id used by the mock test."
  type        = string
  default     = "zone-mock1217"
}

variable "name" {
  description = "Function name used by the mock test."
  type        = string
  default     = "tf-mock-function"
}

variable "content" {
  description = "Function content (JavaScript code) used by the mock test."
  type        = string
  default     = "addEventListener('fetch', e => { e.respondWith(new Response('hello')); });"
}

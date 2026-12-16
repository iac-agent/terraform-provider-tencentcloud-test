variable "region" {
  description = "Tencent Cloud region used to query the TI-ONE preset images, e.g. `ap-guangzhou`."
  type        = string
  default     = "ap-guangzhou"
}

variable "secret_id" {
  description = "Tencent Cloud secret id (injected at execution time; never committed)."
  type        = string
  sensitive   = true
}

variable "secret_key" {
  description = "Tencent Cloud secret key (injected at execution time; never committed)."
  type        = string
  sensitive   = true
}

variable "filter_applicable_module" {
  description = "Value of the `ApplicableModule` filter of DescribePresetImageList, e.g. `Notebook`. The filtered data block only returns preset images whose `applicable_module_list` contains this value."
  type        = string
}

variable "region" {
  description = "Tencent Cloud region where the VPC, subnet, security group and TKE image cache are created (e.g. ap-guangzhou)."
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

variable "name_prefix" {
  description = "Prefix for the names of the VPC, subnet, security group and image cache created by this test, e.g. `tke-imgcache`. Every created object gets a fixed `-tfagentflow` suffix so the test can never collide with an existing resource of the executing account."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9-]{0,40}$", var.name_prefix))
    error_message = "name_prefix must be 1-41 characters long and may only contain letters, digits and hyphens (it becomes part of VPC / subnet / security group / image cache names)."
  }
}

variable "zone" {
  description = "Availability zone of the subnet created for this test (e.g. ap-guangzhou-3). Must belong to `region` and support TKE image caches."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC created for this test. Must be a /16 inside 10.0.0.0/8, 172.16.0.0/12 or 192.168.0.0/16, e.g. `10.98.0.0/16`."
  type        = string
}

variable "subnet_cidr" {
  description = "CIDR block of the subnet created for this test, e.g. `10.98.1.0/24`. Must be part of `vpc_cidr`."
  type        = string
}

variable "images" {
  description = "List of container images used to build the image cache, e.g. `[\"nginx:1.27-alpine\"]`. They must be pullable from the executing account (public images or images of a registry configured in image_registry_credentials)."
  type        = list(string)
}

variable "images_updated" {
  description = "Image list applied by the update run through UpdateImageCache, e.g. `[\"nginx:1.27-alpine\", \"redis:7.2-alpine\"]`. Must differ from `images` to exercise the in-place rebuild path."
  type        = list(string)
}

variable "image_cache_size" {
  description = "Size of the image cache in GiB (e.g. 20, the cloud default)."
  type        = number
  default     = 20
}

variable "image_cache_size_updated" {
  description = "New image cache size in GiB applied by the update run through UpdateImageCache (e.g. 30). Must differ from `image_cache_size`."
  type        = number
  default     = 30
}

variable "retention_days" {
  description = "Retention period of the image cache in days; 0 means it never expires (e.g. 7)."
  type        = number
  default     = 7
}

variable "retention_days_updated" {
  description = "New retention period in days applied by the update run through UpdateImageCache (e.g. 3). Must differ from `retention_days`."
  type        = number
  default     = 3
}

variable "name_suffix" {
  description = "Suffix appended to the image cache name. It is empty for the create run and set to `-renamed` by the update run so the in-place rename path through UpdateImageCache is exercised."
  type        = string
  default     = ""
}

variable "tag_value" {
  description = "Value of the `createdBy` tag attached to the image cache and updated by the update run, so the tag update path through UpdateImageCache is exercised."
  type        = string
  default     = "tf-agentflow"
}

variable "tag_value_updated" {
  description = "New value of the `createdBy` tag applied by the update run through UpdateImageCache. Must differ from `tag_value`."
  type        = string
  default     = "tf-agentflow-updated"
}

variable "owner_uin" {
  description = "OwnerUin of the main account, used as the `ownerUin` tag value of the created image cache. Leave empty to use the OwnerUin of the execution credentials."
  type        = string
  default     = null
}

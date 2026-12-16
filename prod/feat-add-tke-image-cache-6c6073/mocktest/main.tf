provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full TKE image cache: every Optional argument covered by
# CreateImageCache, including the nested image_registry_credentials,
# auto_create_eip_attribute and tags lists/objects.
resource "tencentcloud_tke_image_cache" "full" {
  images           = ["nginx:1.27-alpine", "redis:7.2-alpine"]
  subnet_id        = "subnet-mock0001"
  vpc_id           = "vpc-mock0001"
  image_cache_name = "tf-mock-image-cache"

  security_group_ids = ["sg-mock0001", "sg-mock0002"]

  image_registry_credentials = [
    {
      server   = "harbor.example.com"
      username = "mock-user"
      password = "mock-password"
      name     = "mock-credential"
    },
  ]

  auto_create_eip = true
  auto_create_eip_attribute = {
    delete_policy              = "Never"
    internet_service_provider  = "BGP"
    internet_max_bandwidth_out = 10
  }

  image_cache_size           = 50
  retention_days             = 7
  registry_skip_verify_list  = ["harbor.example.com"]
  registry_http_end_point_list = ["harbor.example.com"]
  resolve_config             = "nameserver 4.4.4.4\nnameserver 8.8.8.8"

  tags = [
    {
      key   = "created_by"
      value = "terraform"
    },
  ]

  timeouts {
    create = "30m"
    update = "30m"
  }
}

# Minimal TKE image cache: only the Required create arguments.
resource "tencentcloud_tke_image_cache" "minimal" {
  images    = ["nginx:1.27-alpine"]
  subnet_id = "subnet-mock0002"
  vpc_id    = "vpc-mock0002"
}

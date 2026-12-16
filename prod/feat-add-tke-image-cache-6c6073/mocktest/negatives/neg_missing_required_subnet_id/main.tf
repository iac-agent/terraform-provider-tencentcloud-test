provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `subnet_id` is a Required argument of
# tencentcloud_tke_image_cache (CreateImageCache.SubnetId, Required).
#
# Verified from the command line because a missing Required argument is a
# Terraform core configuration error that `expect_failures` cannot capture:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
resource "tencentcloud_tke_image_cache" "neg_subnet_id" {
  images = ["nginx:1.27-alpine"]
  # subnet_id intentionally omitted.
  vpc_id = "vpc-neg0002"
}

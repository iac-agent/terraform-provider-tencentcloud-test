provider "tencentcloud" {
  region     = "ap-guangzhou"
  secret_id  = "tf-test-placeholder"
  secret_key = "tf-test-placeholder"
}

# Negative schema case: `images` is a Required argument of
# tencentcloud_tke_image_cache (CreateImageCache.Images, Required).
#
# Verified from the command line because a missing Required argument is a
# Terraform core configuration error that `expect_failures` cannot capture:
#   terraform init -backend=false -plugin-dir=/root/.terraform.d/plugins
#   terraform validate
# Expected: non-zero exit and an error containing "Missing required argument".
resource "tencentcloud_tke_image_cache" "neg_images" {
  # images intentionally omitted.
  subnet_id = "subnet-neg0001"
  vpc_id    = "vpc-neg0001"
}

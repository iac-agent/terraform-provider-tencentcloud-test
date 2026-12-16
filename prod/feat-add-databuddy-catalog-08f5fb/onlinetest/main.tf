provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

locals {
  # Catalog names are unique within the same workspace; the prefix provided at
  # execution time plus a fixed suffix avoids clashing with existing catalogs.
  name = "${var.name_prefix}-tfagentflow"
}

# The online test creates only this new catalog (professional-edition
# Metalake path, which needs no pre-existing connection): no existing cloud
# resource is referenced, and `terraform test` destroys it at the end of the
# run, leaving no residue.
resource "tencentcloud_databuddy_catalog" "example" {
  workspace_id = var.workspace_id
  name         = local.name
  type         = var.catalog_type
  comment      = var.comment
}

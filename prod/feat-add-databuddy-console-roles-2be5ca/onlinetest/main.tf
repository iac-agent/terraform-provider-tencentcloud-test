provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Online test for the tencentcloud_databuddy_console_roles data source
# (ListConsoleRoles, databuddy v20260715).
#
# ListConsoleRoles is a read-only list query with no cloud-side side effects,
# so no resource is created or destroyed and `terraform test` leaves no residue
# behind. The data source id is a random token generated at read time.
data "tencentcloud_databuddy_console_roles" "all" {
  role_keyword = var.role_keyword
}

output "role_ids" {
  value = [for item in data.tencentcloud_databuddy_console_roles.all.items : try(item.basic_info.id, null)]
}

output "role_names" {
  value = [for item in data.tencentcloud_databuddy_console_roles.all.items : try(item.basic_info.name, null)]
}

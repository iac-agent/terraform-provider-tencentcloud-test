provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Query the list of DataBuddy console roles (ListConsoleRoles).
# role_keyword is Optional; when omitted the data source lists all roles.
data "tencentcloud_databuddy_console_roles" "all" {
  role_keyword = var.role_keyword
}

output "role_ids" {
  value = [for item in data.tencentcloud_databuddy_console_roles.all.items : item.basic_info.id]
}

output "role_names" {
  value = [for item in data.tencentcloud_databuddy_console_roles.all.items : item.basic_info.name]
}

output "first_role_module_ids" {
  value = length(data.tencentcloud_databuddy_console_roles.all.items) > 0 ? [
    for perm in data.tencentcloud_databuddy_console_roles.all.items[0].permissions : perm.module_id
  ] : []
}

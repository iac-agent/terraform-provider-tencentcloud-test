provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full configuration: both Required arguments (cluster_id / instance_name, the
# newly wired Change=Replace field mapped to AddInstances.InstanceName) plus the
# Optional arguments of the resource version.
resource "tencentcloud_cynosdb_readonly_instance" "full" {
  cluster_id    = "cynosdbmysql-mockcluster01"
  instance_name = "tf-mock-readonly-full"

  instance_cpu_core    = 2
  instance_memory_size = 4
  vpc_id               = "vpc-mock00001"
  subnet_id            = "subnet-mock00001"
  force_delete         = true

  instance_maintain_weekdays   = ["Mon", "Wed", "Fri"]
  instance_maintain_start_time = 10800
  instance_maintain_duration   = 3600
}

# Minimal configuration: only the two Required arguments; every Optional /
# Optional+Computed argument omitted and must still be accepted by the schema.
resource "tencentcloud_cynosdb_readonly_instance" "minimal" {
  cluster_id    = "cynosdbmysql-mockcluster02"
  instance_name = "tf-mock-readonly-minimal"
}

output "full_id" {
  value = tencentcloud_cynosdb_readonly_instance.full.id
}

output "minimal_id" {
  value = tencentcloud_cynosdb_readonly_instance.minimal.id
}

output "full_instance_name" {
  value = tencentcloud_cynosdb_readonly_instance.full.instance_name
}

output "minimal_instance_name" {
  value = tencentcloud_cynosdb_readonly_instance.minimal.instance_name
}

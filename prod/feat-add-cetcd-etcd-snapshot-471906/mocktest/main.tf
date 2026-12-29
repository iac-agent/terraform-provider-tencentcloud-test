provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# Full configuration: every CreateEtcdSnapshot input parameter of the
# authoritative data (instance_id / snapshot_name Required, user / password
# Optional) is exercised. Create calls CreateEtcdSnapshot, read calls
# DescribeEtcdSnapshots (list addressed by instance_id, item matched by
# snapshot_name), delete calls DeleteEtcdSnapshot. The cloud exposes no update
# API, so every configurable attribute is ForceNew.
resource "tencentcloud_cetcd_etcd_snapshot" "full" {
  instance_id   = var.instance_id
  snapshot_name = var.snapshot_name
  user          = var.backup_user
  password      = var.backup_password
}

# Minimal configuration: only the two Required parameters. The Optional
# credentials (user / password) are omitted; the Computed size is filled from
# the mocked DescribeEtcdSnapshots read-back.
resource "tencentcloud_cetcd_etcd_snapshot" "minimal" {
  instance_id   = "etcd-mock0002"
  snapshot_name = "tf-mock-snapshot-minimal"
}

output "snapshot_ids" {
  description = "Composite ids (instance_id#snapshot_name) of the mocked etcd snapshots."
  value = [
    tencentcloud_cetcd_etcd_snapshot.full.id,
    tencentcloud_cetcd_etcd_snapshot.minimal.id,
  ]
}

output "full_size" {
  description = "Size reported by the mocked read-back of the 'full' snapshot."
  value       = tencentcloud_cetcd_etcd_snapshot.full.size
}

output "snapshot_by_name" {
  description = "Lookup snapshot_name -> id over the mocked snapshots."
  value = {
    for s in [tencentcloud_cetcd_etcd_snapshot.full, tencentcloud_cetcd_etcd_snapshot.minimal] : s.snapshot_name => s.id
  }
}

output "full_id_parts" {
  description = "Composite id of the 'full' snapshot split into instance id and snapshot name."
  value = {
    instance_id   = split("#", tencentcloud_cetcd_etcd_snapshot.full.id)[0]
    snapshot_name = split("#", tencentcloud_cetcd_etcd_snapshot.full.id)[1]
  }
}

# Mock tests for the tencentcloud_cetcd_etcd_snapshot resource (cetcd
# v20220325): CreateEtcdSnapshot write, DescribeEtcdSnapshots read (list by
# instance_id, matched by snapshot_name), DeleteEtcdSnapshot delete.
#
# The overrides mock the read-back item of DescribeEtcdSnapshots (Snapshots[].
# Name / Size) with self-invented placeholder values. The state id is the
# composite key instance_id#snapshot_name (parent first, built from the create
# inputs because the create API returns no id of its own). All attribute names
# and types come from the resource schema (authoritative data).

override_resource {
  target = tencentcloud_cetcd_etcd_snapshot.full
  values = {
    id   = "etcd-mock0001#tf-mock-snapshot"
    size = 1024
  }
}

override_resource {
  target = tencentcloud_cetcd_etcd_snapshot.minimal
  values = {
    id   = "etcd-mock0002#tf-mock-snapshot-minimal"
    size = 2048
  }
}

# Schema: the two Required parameters (instance_id / snapshot_name) alone pass
# the provider schema check; the Optional user / password default to null.
run "plan_minimal_required_only" {
  command = plan

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot.minimal.instance_id == "etcd-mock0002" && tencentcloud_cetcd_etcd_snapshot.minimal.snapshot_name == "tf-mock-snapshot-minimal" && tencentcloud_cetcd_etcd_snapshot.minimal.user == null && tencentcloud_cetcd_etcd_snapshot.minimal.password == null
    error_message = "minimal configuration with only the Required parameters should pass the provider schema check"
  }
}

# Schema: full parameter set with variable-driven values (instance_id /
# snapshot_name / user / sensitive password) is accepted by the provider.
run "plan_full_with_credentials" {
  command = plan

  variables {
    instance_id     = "etcd-mock0009"
    snapshot_name   = "tf-mock-snapshot-renamed"
    backup_user     = "tf-mock-user"
    backup_password = "tf-mock-pass"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot.full.instance_id == "etcd-mock0009" && tencentcloud_cetcd_etcd_snapshot.full.snapshot_name == "tf-mock-snapshot-renamed"
    error_message = "variable-driven instance_id / snapshot_name should be accepted by the provider schema"
  }

  assert {
    condition     = tencentcloud_cetcd_etcd_snapshot.full.user == "tf-mock-user" && nonsensitive(tencentcloud_cetcd_etcd_snapshot.full.password) == "tf-mock-pass"
    error_message = "optional user / password should be accepted by the provider schema"
  }
}

# Apply with the mocked DescribeEtcdSnapshots read-back: configuration is
# accepted, outputs / references resolve, computed size comes from the mock.
run "create_snapshots" {
  command = apply

  assert {
    condition     = output.snapshot_ids == ["etcd-mock0001#tf-mock-snapshot", "etcd-mock0002#tf-mock-snapshot-minimal"]
    error_message = "snapshot_ids output should resolve both mocked composite ids"
  }

  assert {
    condition     = output.full_size == 1024 && tencentcloud_cetcd_etcd_snapshot.minimal.size == 2048
    error_message = "computed size should come from the mocked read-back"
  }

  assert {
    condition     = output.snapshot_by_name["tf-mock-snapshot-minimal"] == "etcd-mock0002#tf-mock-snapshot-minimal" && length(output.snapshot_by_name) == 2
    error_message = "snapshot_by_name output should map both snapshots"
  }

  assert {
    condition     = output.full_id_parts.instance_id == tencentcloud_cetcd_etcd_snapshot.full.instance_id && output.full_id_parts.snapshot_name == tencentcloud_cetcd_etcd_snapshot.full.snapshot_name
    error_message = "composite id should split back into the configured instance_id / snapshot_name"
  }
}

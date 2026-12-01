# Mock tests for the tencentcloud_cls_cloud_product_log_task_v2 resource
# (CreateCloudProductLogCollection, CLS v2020-10-16).
#
# Mock strategy:
# - Terraform test overrides replace the real cloud Create/Read round trip, so
#   each resource block under test gets an override_resource with self-chosen
#   plausible values for the cloud-returned attributes (logset_id / topic_id /
#   logset_name / topic_name / extend).
# - extend is a cloud-computed attribute of the v2 resource and is not set in
#   the configuration; it is asserted against the overridden mock value that
#   simulates the value returned by the cloud Read.

override_resource {
  target = tencentcloud_cls_cloud_product_log_task_v2.cdb_audit
  values = {
    logset_id   = "logset-1a2b3c4d"
    topic_id    = "topic-5e6f7a8b"
    logset_name = "tf-mock-logset-cdb"
    topic_name  = "tf-mock-topic-cdb"
    extend      = "{\"Content\":\"\",\"ServiceName\":[\"HDFS\",\"KNOX\",\"YARN\",\"ZOOKEEPER\"],\"Policy\":0}"
  }
}

override_resource {
  target = tencentcloud_cls_cloud_product_log_task_v2.bh_filelog
  values = {
    logset_id   = "logset-9d8c7b6a"
    topic_id    = "topic-0f1e2d3c"
    logset_name = "tf-mock-logset-bh"
    topic_name  = "tf-mock-topic-bh"
    extend      = ""
  }
}

run "create_cdb_audit_cloud_product_log_task_v2" {
  command = apply

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task_v2.cdb_audit.instance_id == "cdb-10000001"
    error_message = "instance_id should keep the configured value"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task_v2.cdb_audit.assumer_name == "CDB" && tencentcloud_cls_cloud_product_log_task_v2.cdb_audit.log_type == "CDB-AUDIT"
    error_message = "assumer_name / log_type should keep the configured values"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task_v2.cdb_audit.cloud_product_region == "gz" && tencentcloud_cls_cloud_product_log_task_v2.cdb_audit.cls_region == "ap-guangzhou"
    error_message = "cloud_product_region (short region code for CDB-AUDIT) / cls_region should keep the configured values"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task_v2.cdb_audit.logset_id == "logset-1a2b3c4d" && tencentcloud_cls_cloud_product_log_task_v2.cdb_audit.topic_id == "topic-5e6f7a8b"
    error_message = "logset_id / topic_id should match the overridden mock values returned by the cloud"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task_v2.cdb_audit.logset_name == "tf-mock-logset-cdb" && tencentcloud_cls_cloud_product_log_task_v2.cdb_audit.topic_name == "tf-mock-topic-cdb"
    error_message = "logset_name / topic_name should keep the configured names"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task_v2.cdb_audit.extend == "{\"Content\":\"\",\"ServiceName\":[\"HDFS\",\"KNOX\",\"YARN\",\"ZOOKEEPER\"],\"Policy\":0}"
    error_message = "extend should match the overridden mock value returned by the cloud"
  }
}

run "create_bh_filelog_cloud_product_log_task_v2" {
  command = apply

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task_v2.bh_filelog.instance_id == "bh-mock-instance-01" && tencentcloud_cls_cloud_product_log_task_v2.bh_filelog.assumer_name == "BH" && tencentcloud_cls_cloud_product_log_task_v2.bh_filelog.log_type == "BH-FILELOG"
    error_message = "instance_id / assumer_name / log_type should keep the configured values"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task_v2.bh_filelog.cloud_product_region == "general-polaris" && tencentcloud_cls_cloud_product_log_task_v2.bh_filelog.cls_region == "ap-guangzhou"
    error_message = "cloud_product_region (polaris name for BH) / cls_region should keep the configured values"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task_v2.bh_filelog.logset_id == "logset-9d8c7b6a" && tencentcloud_cls_cloud_product_log_task_v2.bh_filelog.topic_id == "topic-0f1e2d3c"
    error_message = "logset_id / topic_id should keep the explicitly configured IDs"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task_v2.bh_filelog.logset_name == "tf-mock-logset-bh" && tencentcloud_cls_cloud_product_log_task_v2.bh_filelog.topic_name == "tf-mock-topic-bh"
    error_message = "logset_name / topic_name should match the overridden mock values returned by the cloud"
  }
}

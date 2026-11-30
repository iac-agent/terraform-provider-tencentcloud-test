# Mock tests for the tencentcloud_cls_cloud_product_log_task resource
# (CreateCloudProductLogCollection, CLS v2020-10-16).
#
# Notes on the mock strategy:
# - Terraform 1.11 test overrides replace the real cloud Create/Read round
#   trip, so each resource block under test gets an override_resource with
#   self-chosen plausible values for the cloud-returned attributes
#   (logset_id / topic_id).
# - The resource is deprecated in favor of `tencentcloud_cls_cloud_product_log_task_v2`,
#   which only emits a warning and does not affect the test result.
# - The v1 schema exposes no `extend` attribute (unlike the v2 resource), so
#   extend is not asserted here.

override_resource {
  target = tencentcloud_cls_cloud_product_log_task.basic
  values = {
    logset_id = "logset-1a2b3c4d"
    topic_id  = "topic-5e6f7a8b"
  }
}

override_resource {
  target = tencentcloud_cls_cloud_product_log_task.minimal
  values = {
    logset_id   = "logset-9d8c7b6a"
    logset_name = "tf-mock-logset-apis"
    topic_id    = "topic-0f1e2d3c"
    topic_name  = "tf-mock-topic-apis"
  }
}

run "create_basic_cloud_product_log_task" {
  command = apply

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task.basic.instance_id == "cdb-10000001"
    error_message = "instance_id should keep the configured value"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task.basic.assumer_name == "CDB" && tencentcloud_cls_cloud_product_log_task.basic.log_type == "CDB-AUDIT"
    error_message = "assumer_name / log_type should keep the configured values"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task.basic.cloud_product_region == "gz" && tencentcloud_cls_cloud_product_log_task.basic.cls_region == "ap-guangzhou"
    error_message = "cloud_product_region / cls_region should keep the configured values"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task.basic.logset_name == "tf-mock-logset-basic" && tencentcloud_cls_cloud_product_log_task.basic.topic_name == "tf-mock-topic-basic"
    error_message = "logset_name / topic_name should keep the configured names"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task.basic.logset_id == "logset-1a2b3c4d" && tencentcloud_cls_cloud_product_log_task.basic.topic_id == "topic-5e6f7a8b"
    error_message = "logset_id / topic_id should match the overridden mock values returned by the cloud"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task.basic.tags[0].key == "createdBy" && tencentcloud_cls_cloud_product_log_task.basic.tags[0].value == "terraform"
    error_message = "tags should keep the configured key/value list"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task.basic.topic_config[0].partition_count == 2 && tencentcloud_cls_cloud_product_log_task.basic.topic_config[0].storage_type == "hot" && tencentcloud_cls_cloud_product_log_task.basic.topic_config[0].period == 10
    error_message = "topic_config should keep the configured partition_count / storage_type / period"
  }
}

run "create_minimal_cloud_product_log_task" {
  command = apply

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task.minimal.instance_id == "cls-mock-apis-instance" && tencentcloud_cls_cloud_product_log_task.minimal.assumer_name == "APIS" && tencentcloud_cls_cloud_product_log_task.minimal.log_type == "APIS-ACCESS"
    error_message = "instance_id / assumer_name / log_type should keep the configured values"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task.minimal.cloud_product_region == "gz" && tencentcloud_cls_cloud_product_log_task.minimal.cls_region == "ap-guangzhou"
    error_message = "cloud_product_region / cls_region should keep the configured values"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task.minimal.logset_id == "logset-9d8c7b6a" && tencentcloud_cls_cloud_product_log_task.minimal.topic_id == "topic-0f1e2d3c"
    error_message = "logset_id / topic_id should match the overridden mock values returned by the cloud"
  }

  assert {
    condition     = tencentcloud_cls_cloud_product_log_task.minimal.logset_name == "tf-mock-logset-apis" && tencentcloud_cls_cloud_product_log_task.minimal.topic_name == "tf-mock-topic-apis"
    error_message = "logset_name / topic_name should keep the configured names"
  }
}

# Mock tests for the tencentcloud_tione_images data source
# (DescribePresetImageList, tione v20211111).
#
# All request parameters are Optional (ti_project_id / filters / order_field /
# order) and preset_image_list is Computed. In override mode the provider Read
# is not executed, and override_data cannot build a list-of-object value for a
# framework ListNestedAttribute, so preset_image_list stays an empty list here.
# Field mapping is covered by Go unit tests in the provider repository.

override_data {
  target = data.tencentcloud_tione_images.all
  values = {}
}

override_data {
  target = data.tencentcloud_tione_images.filtered
  values = {}
}

# Schema check: every request parameter is Optional, so a data block with no
# arguments must pass plan.
run "plan_minimal" {
  command = plan
}

run "query_all_images" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_images.all.id != ""
    error_message = "data source id should be a non-empty generated token"
  }

  assert {
    condition     = length(data.tencentcloud_tione_images.all.preset_image_list) == 0
    error_message = "preset_image_list should be an empty list under override_data (list-of-object not mockable)"
  }
}

run "query_filtered_images" {
  command = apply

  assert {
    condition     = data.tencentcloud_tione_images.filtered.id != ""
    error_message = "filtered data source id should be a non-empty generated token"
  }

  assert {
    condition     = data.tencentcloud_tione_images.filtered.ti_project_id == "tf-test-ti-project"
    error_message = "ti_project_id should keep the configured workspace id"
  }

  assert {
    condition = data.tencentcloud_tione_images.filtered.filters[0].name == "Framework" && data.tencentcloud_tione_images.filtered.filters[0].values == tolist(["Pytorch"]) && data.tencentcloud_tione_images.filtered.filters[0].negative == false && data.tencentcloud_tione_images.filtered.filters[0].fuzzy == false
    error_message = "filters should keep the configured name / values / negative / fuzzy"
  }

  assert {
    condition     = data.tencentcloud_tione_images.filtered.order_field == tolist(["CreateTime"]) && data.tencentcloud_tione_images.filtered.order == tolist(["Desc"])
    error_message = "order_field / order should keep the configured sort options"
  }

  assert {
    condition     = length(data.tencentcloud_tione_images.filtered.preset_image_list) == 0
    error_message = "filtered preset_image_list should be an empty list under override_data"
  }
}

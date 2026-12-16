# Online test for the `tencentcloud_tione_images` data source
# (DescribePresetImageList, tione v2021-11-11).
#
# No override_data / mock values are used: every run block applies the data
# blocks against the real cloud API and asserts the actual DescribePresetImageList
# response. The API is a pure read with no side effects, so nothing is created
# and nothing has to be destroyed afterwards.

run "query_all_preset_images" {
  command = apply

  # --- identity of the data source read ---
  assert {
    condition     = data.tencentcloud_tione_images.all.id != null && data.tencentcloud_tione_images.all.id != ""
    error_message = "the data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_images.all.id}"
  }

  # --- the real cloud returns at least one preset image in the region ---
  assert {
    condition     = length(data.tencentcloud_tione_images.all.preset_image_list) > 0
    error_message = "DescribePresetImageList should return at least one preset image from the real cloud, got ${length(data.tencentcloud_tione_images.all.preset_image_list)} entries"
  }

  # --- every returned image carries the key identity attributes ---
  assert {
    condition = alltrue([
      for img in data.tencentcloud_tione_images.all.preset_image_list :
      img.image_id != null && img.image_id != ""
    ])
    error_message = "every preset image should carry a non-empty image_id, got: ${jsonencode([for img in data.tencentcloud_tione_images.all.preset_image_list : img.image_id])}"
  }

  assert {
    condition = alltrue([
      for img in data.tencentcloud_tione_images.all.preset_image_list :
      img.image_name != null && img.image_name != ""
    ])
    error_message = "every preset image should carry a non-empty image_name, got: ${jsonencode([for img in data.tencentcloud_tione_images.all.preset_image_list : img.image_name])}"
  }

  assert {
    condition = alltrue([
      for img in data.tencentcloud_tione_images.all.preset_image_list :
      img.framework != null && img.framework != ""
    ])
    error_message = "every preset image should carry a non-empty framework, got: ${jsonencode([for img in data.tencentcloud_tione_images.all.preset_image_list : img.framework])}"
  }

  # --- applicable_module_list is mapped as a list of strings ---
  assert {
    condition = alltrue([
      for img in data.tencentcloud_tione_images.all.preset_image_list :
      img.applicable_module_list != null && length(img.applicable_module_list) > 0
    ])
    error_message = "every preset image should list at least one applicable module, got: ${jsonencode([for img in data.tencentcloud_tione_images.all.preset_image_list : img.applicable_module_list])}"
  }

  # --- boolean attributes are exposed as real booleans ---
  assert {
    condition = alltrue([
      for img in data.tencentcloud_tione_images.all.preset_image_list :
      can(tobool(img.support_distributed_deploy)) && can(tobool(img.is_latest_stable))
    ])
    error_message = "support_distributed_deploy and is_latest_stable should be booleans for every preset image"
  }
}

run "filter_by_applicable_module" {
  command = apply

  # --- identity of the filtered data source read ---
  assert {
    condition     = data.tencentcloud_tione_images.module_filtered.id != null && data.tencentcloud_tione_images.module_filtered.id != ""
    error_message = "the filtered data source id should be a non-empty random token generated at read time, got: ${data.tencentcloud_tione_images.module_filtered.id}"
  }

  # --- the configured filters / sort inputs are echoed into state unchanged ---
  assert {
    condition     = data.tencentcloud_tione_images.module_filtered.filters[0].name == "ApplicableModule"
    error_message = "filters[0].name should keep the configured value ApplicableModule, got: ${data.tencentcloud_tione_images.module_filtered.filters[0].name}"
  }

  assert {
    condition     = data.tencentcloud_tione_images.module_filtered.filters[0].values == tolist([var.filter_applicable_module])
    error_message = "filters[0].values should keep the configured value ${jsonencode([var.filter_applicable_module])}, got: ${jsonencode(data.tencentcloud_tione_images.module_filtered.filters[0].values)}"
  }

  assert {
    condition     = data.tencentcloud_tione_images.module_filtered.filters[0].negative == false && data.tencentcloud_tione_images.module_filtered.filters[0].fuzzy == false
    error_message = "filters[0].negative / filters[0].fuzzy should keep the configured false flags"
  }

  assert {
    condition     = data.tencentcloud_tione_images.module_filtered.order_field == tolist(["ImageRepo"])
    error_message = "order_field should keep the configured value [\"ImageRepo\"], got: ${jsonencode(data.tencentcloud_tione_images.module_filtered.order_field)}"
  }

  assert {
    condition     = data.tencentcloud_tione_images.module_filtered.order == tolist(["Desc"])
    error_message = "order should keep the configured value [\"Desc\"], got: ${jsonencode(data.tencentcloud_tione_images.module_filtered.order)}"
  }

  # --- the filtered view still returns images from the real cloud ---
  assert {
    condition     = length(data.tencentcloud_tione_images.module_filtered.preset_image_list) > 0
    error_message = "the ApplicableModule=${var.filter_applicable_module} filter should return at least one preset image, got ${length(data.tencentcloud_tione_images.module_filtered.preset_image_list)} entries"
  }

  # --- read-back consistency: every returned image is applicable to the filtered module ---
  assert {
    condition = alltrue([
      for img in data.tencentcloud_tione_images.module_filtered.preset_image_list :
      contains(img.applicable_module_list, var.filter_applicable_module)
    ])
    error_message = "every preset image of the filtered view should list ${var.filter_applicable_module} in applicable_module_list, got: ${jsonencode([for img in data.tencentcloud_tione_images.module_filtered.preset_image_list : img.applicable_module_list])}"
  }

  # --- every image of the filtered view still carries a non-empty image_id ---
  assert {
    condition = alltrue([
      for img in data.tencentcloud_tione_images.module_filtered.preset_image_list :
      img.image_id != null && img.image_id != ""
    ])
    error_message = "every preset image of the filtered view should carry a non-empty image_id"
  }
}

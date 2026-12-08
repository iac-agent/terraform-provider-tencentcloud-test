provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_csip_cfg_risk_pdf_report_export_job is a Framework action: a
# one-time CreateCFGRiskPDFReportExportJob invocation that waits for the
# asynchronous export job to finish. It holds no state and has no referenceable
# output attributes, so it is declared with an `action` block and invoked during
# apply through lifecycle.action_trigger (see terraform_data below), or
# explicitly with `terraform apply -invoke=action.<type>.<label>`.

action "tencentcloud_csip_cfg_risk_pdf_report_export_job" "export_job" {
  config {
    standard_id   = var.standard_id
    member_id     = var.member_id
    filters       = var.filters
    limit         = var.limit
    offset        = var.offset
    order         = var.order
    by            = var.by
    asset_tag_ids = var.asset_tag_ids

    timeouts {
      invoke = var.invoke_timeout
    }
  }
}

# Built-in trigger resource: creating it invokes the action above.
resource "terraform_data" "export_trigger" {
  input = "create csip cfg risk pdf report export job"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_csip_cfg_risk_pdf_report_export_job.export_job]
      on_failure = halt
    }
  }
}

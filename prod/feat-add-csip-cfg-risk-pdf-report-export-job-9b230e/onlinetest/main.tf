provider "tencentcloud" {
  region     = var.region
  secret_id  = var.secret_id
  secret_key = var.secret_key
}

# tencentcloud_csip_cfg_risk_pdf_report_export_job is a Framework action: a
# one-time CreateCFGRiskPDFReportExportJob invocation (CSIP 2022-11-21) that
# waits for the asynchronous export job to reach SUCCESS (polling
# DescribeExportJobDownloadURL). An action holds no state and exposes no
# referenceable attributes, so the online verification is: the real cloud
# invoke succeeds end to end (any API error or a non-SUCCESS export status
# fails the apply through on_failure = halt) and the action_trigger wiring
# fires both configurations.
#
# The action references no existing cloud resource: the only business input is
# the compliance standard ID (var.standard_id) whose risk report is exported.
# The export job is transient (the generated PDF simply becomes downloadable),
# so `terraform test` — which destroys the terraform_data triggers — leaves no
# cloud-side residue behind.

# Case 1: minimal config — only the Required standard_id, all Optional
# attributes omitted.
action "tencentcloud_csip_cfg_risk_pdf_report_export_job" "export_minimal" {
  config {
    standard_id = var.standard_id

    timeouts {
      invoke = var.invoke_timeout
    }
  }
}

# Case 2: full config — the nested filter object, pagination (limit/offset,
# safe defaults in variables.tf) plus the remaining optional variables
# (order/by/member_id/asset_tag_ids, set at execution time when applicable).
# This exercises the full schema mapping against the real cloud.
action "tencentcloud_csip_cfg_risk_pdf_report_export_job" "export_full" {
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

# Built-in trigger resource: creating it invokes the minimal action above.
resource "terraform_data" "export_minimal" {
  input = "create csip cfg risk pdf report export job (minimal config)"

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_csip_cfg_risk_pdf_report_export_job.export_minimal]
      on_failure = halt
    }
  }
}

# Built-in trigger resource: creating it invokes the full action above.
# depends_on pins the minimal -> full ordering within the single apply.
resource "terraform_data" "export_full" {
  input = "create csip cfg risk pdf report export job (full config)"

  depends_on = [terraform_data.export_minimal]

  lifecycle {
    action_trigger {
      events     = [after_create]
      actions    = [action.tencentcloud_csip_cfg_risk_pdf_report_export_job.export_full]
      on_failure = halt
    }
  }
}

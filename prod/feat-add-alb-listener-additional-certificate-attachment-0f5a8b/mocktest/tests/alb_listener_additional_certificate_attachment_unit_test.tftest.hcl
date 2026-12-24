# Mock tests for tencentcloud_alb_listener_additional_certificate_attachment
# (AssociateListenerAdditionalCertificates / DescribeListenerCertificates /
#  DisassociateListenerAdditionalCertificates, alb v20251030).
#
# Schema authority: the attachment exposes three Required string arguments
# (load_balancer_id / listener_id / certificate_id), the Computed identity
# attribute id (formatted as <load_balancer_id>#<listener_id>#<certificate_id>)
# and the Optional timeouts block (create / delete durations).
#
# Coverage:
#  1. plan with the full config (Required + timeouts block) -> schema accepts
#     the optional timeouts block;
#  2. plan with the minimal config (only Required arguments) -> Optional
#     block may be omitted;
#  3. apply with override_resource -> configuration accepted, computed id
#     resolves, outputs/references resolve;
#  4. Required-argument negatives (neg_missing_required_load_balancer_id /
#     neg_missing_required_listener_id) are verified from the command line
#     (negatives/ + run_negatives.sh) because "Missing required argument" is
#     a Terraform core config error that expect_failures cannot capture.

override_resource {
  target = tencentcloud_alb_listener_additional_certificate_attachment.full
  values = {
    id = "alb-mock0002#lst-mock0002#cert-mock0002"
  }
}

override_resource {
  target = tencentcloud_alb_listener_additional_certificate_attachment.minimal
  values = {
    id = "alb-mock0001#lst-mock0001#cert-mock0001"
  }
}

# Full config schema plan: Required identifiers plus the Optional timeouts
# block are validated against the provider schema.
run "full_config_plan" {
  command = plan

  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.full.load_balancer_id == "alb-mock0002" && tencentcloud_alb_listener_additional_certificate_attachment.full.listener_id == "lst-mock0002" && tencentcloud_alb_listener_additional_certificate_attachment.full.certificate_id == "cert-mock0002"
    error_message = "Required arguments load_balancer_id / listener_id / certificate_id should keep configured values during plan"
  }

  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.full.timeouts.create == "20m" && tencentcloud_alb_listener_additional_certificate_attachment.full.timeouts.delete == "20m"
    error_message = "Optional timeouts block (create/delete) should be accepted by the schema and planned"
  }
}

# Minimal config schema plan: Required arguments only, timeouts omitted.
run "minimal_config_plan" {
  command = plan

  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.minimal.load_balancer_id == "alb-mock0001" && tencentcloud_alb_listener_additional_certificate_attachment.minimal.listener_id == "lst-mock0001" && tencentcloud_alb_listener_additional_certificate_attachment.minimal.certificate_id == "cert-mock0001"
    error_message = "minimal Required-only config should plan successfully with configured values"
  }
}

# Apply with override_resource: configuration accepted by the provider, mocked
# identity attribute resolvable and outputs referenceable.
run "full_config_apply" {
  command = apply

  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.full.id == "alb-mock0002#lst-mock0002#cert-mock0002"
    error_message = "computed id should resolve to the mocked composite identity"
  }

  assert {
    condition     = output.full_id == "alb-mock0002#lst-mock0002#cert-mock0002" && output.full_load_balancer_id == "alb-mock0002" && output.full_listener_id == "lst-mock0002" && output.full_certificate_id == "cert-mock0002"
    error_message = "outputs referencing the resource identity and configured arguments should resolve"
  }
}

run "minimal_config_apply" {
  command = apply

  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.minimal.id == "alb-mock0001#lst-mock0001#cert-mock0001" && output.minimal_id == "alb-mock0001#lst-mock0001#cert-mock0001"
    error_message = "minimal resource identity should resolve through state and output"
  }

  assert {
    condition     = tencentcloud_alb_listener_additional_certificate_attachment.minimal.load_balancer_id == "alb-mock0001" && tencentcloud_alb_listener_additional_certificate_attachment.minimal.listener_id == "lst-mock0001" && tencentcloud_alb_listener_additional_certificate_attachment.minimal.certificate_id == "cert-mock0001"
    error_message = "minimal configured identifiers should be persisted in state"
  }
}

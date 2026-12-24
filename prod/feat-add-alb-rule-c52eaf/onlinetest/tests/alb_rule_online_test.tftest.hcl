# Online tests for tencentcloud_alb_rule (ALB v20251030).
# `terraform test` runs these against the real cloud (no override_resource /
# mocks): every assert checks the values returned by CreateRules and the
# DescribeRules read-back. load_balancer_id and listener_id are dependency ids
# injected through TF_VAR_ at execution time. `terraform test` destroys the
# rule at the end of the run, so nothing is left behind on the cloud.

run "apply_create_rule" {
  command = apply

  # --- identity & locators ---

  assert {
    condition     = can(regex("^rule-[0-9A-Za-z]+$", tencentcloud_alb_rule.this.id))
    error_message = "rule state id should be a rule- forwarding rule id, got: ${tencentcloud_alb_rule.this.id}"
  }

  assert {
    condition     = tencentcloud_alb_rule.this.load_balancer_id == var.load_balancer_id
    error_message = "rule load_balancer_id should echo the configured load balancer, got: ${tencentcloud_alb_rule.this.load_balancer_id}"
  }

  assert {
    condition     = tencentcloud_alb_rule.this.listener_id == var.listener_id
    error_message = "rule listener_id should echo the configured listener, got: ${tencentcloud_alb_rule.this.listener_id}"
  }

  # --- required attributes read back from DescribeRules ---

  assert {
    condition     = tencentcloud_alb_rule.this.priority == var.priority
    error_message = "rule priority should read back the configured ${var.priority}, got: ${tencentcloud_alb_rule.this.priority}"
  }

  assert {
    condition     = tencentcloud_alb_rule.this.rule_name == var.rule_name
    error_message = "rule rule_name should read back the configured ${var.rule_name}, got: ${tencentcloud_alb_rule.this.rule_name}"
  }

  assert {
    condition     = length([for c in tencentcloud_alb_rule.this.conditions : c if c.type == "Path"]) == 1
    error_message = "rule should read back exactly one Path condition, got: ${jsonencode(tencentcloud_alb_rule.this.conditions)}"
  }

  assert {
    condition     = contains(tolist(one([for c in tencentcloud_alb_rule.this.conditions : c if c.type == "Path"]).path_config), var.rule_path)
    error_message = "Path condition should read back the configured ${var.rule_path}, got: ${jsonencode(one([for c in tencentcloud_alb_rule.this.conditions : c if c.type == "Path"]).path_config)}"
  }

  assert {
    condition     = length(tencentcloud_alb_rule.this.actions) == 1
    error_message = "rule should read back exactly one action, got: ${jsonencode(tencentcloud_alb_rule.this.actions)}"
  }

  assert {
    condition     = one([for a in tencentcloud_alb_rule.this.actions : a if a.type == "Redirect"]) != null
    error_message = "the action should read back type Redirect, got: ${jsonencode(tencentcloud_alb_rule.this.actions)}"
  }

  assert {
    condition     = one([for a in tencentcloud_alb_rule.this.actions : a if a.type == "Redirect"]).redirect_config.http_code == 301
    error_message = "redirect action http_code should read back 301, got: ${jsonencode(one([for a in tencentcloud_alb_rule.this.actions : a if a.type == "Redirect"]).redirect_config)}"
  }

  assert {
    condition     = one([for a in tencentcloud_alb_rule.this.actions : a if a.type == "Redirect"]).redirect_config.path == "/redirected"
    error_message = "redirect action path should read back /redirected, got: ${jsonencode(one([for a in tencentcloud_alb_rule.this.actions : a if a.type == "Redirect"]).redirect_config)}"
  }

  # --- Optional+Computed defaults ---

  assert {
    condition     = tencentcloud_alb_rule.this.direction == "Request"
    error_message = "unconfigured direction should read back the cloud default Request, got: ${tencentcloud_alb_rule.this.direction}"
  }

  assert {
    condition     = one([for t in tencentcloud_alb_rule.this.tags : t if t.tag_key == "usage"]) != null && one([for t in tencentcloud_alb_rule.this.tags : t if t.tag_key == "usage"]).tag_value == "agentflow-online-test"
    error_message = "configured tag usage=agentflow-online-test should be present, got: ${jsonencode(tencentcloud_alb_rule.this.tags)}"
  }
}

# In-place update through ModifyRulesAttributes: rule_name / priority /
# conditions are the updatable attributes (direction and tags are create-only
# and carry replace modifiers, so they are left untouched). The id stability
# assert proves the update did not degenerate into destroy + recreate.
run "update_rule_attributes" {
  command = apply

  variables {
    rule_name = "ai-online-c52eaf-renamed"
    priority  = 9998
    rule_path = "/renamed"
  }

  assert {
    condition     = tencentcloud_alb_rule.this.id == output.rule_id
    error_message = "update should be in-place: rule id must stay ${output.rule_id}, got: ${tencentcloud_alb_rule.this.id} (a change means ModifyRulesAttributes degenerated into a replacement)"
  }

  assert {
    condition     = tencentcloud_alb_rule.this.rule_name == "ai-online-c52eaf-renamed"
    error_message = "rule rule_name should read back the renamed ai-online-c52eaf-renamed, got: ${tencentcloud_alb_rule.this.rule_name}"
  }

  assert {
    condition     = tencentcloud_alb_rule.this.priority == 9998
    error_message = "rule priority should read back the updated 9998, got: ${tencentcloud_alb_rule.this.priority}"
  }

  assert {
    condition     = contains(tolist(one([for c in tencentcloud_alb_rule.this.conditions : c if c.type == "Path"]).path_config), "/renamed")
    error_message = "Path condition should read back the updated /renamed, got: ${jsonencode(one([for c in tencentcloud_alb_rule.this.conditions : c if c.type == "Path"]).path_config)}"
  }

  # Attributes not touched by the update must survive ModifyRulesAttributes.

  assert {
    condition     = one([for a in tencentcloud_alb_rule.this.actions : a if a.type == "Redirect"]).redirect_config.http_code == 301
    error_message = "redirect action http_code should still read back 301 after the update, got: ${jsonencode(one([for a in tencentcloud_alb_rule.this.actions : a if a.type == "Redirect"]).redirect_config)}"
  }

  assert {
    condition     = tencentcloud_alb_rule.this.direction == "Request"
    error_message = "direction should still read back Request after the update, got: ${tencentcloud_alb_rule.this.direction}"
  }

  assert {
    condition     = one([for t in tencentcloud_alb_rule.this.tags : t if t.tag_key == "usage"]) != null && one([for t in tencentcloud_alb_rule.this.tags : t if t.tag_key == "usage"]).tag_value == "agentflow-online-test"
    error_message = "configured tag usage=agentflow-online-test should survive the update, got: ${jsonencode(tencentcloud_alb_rule.this.tags)}"
  }
}

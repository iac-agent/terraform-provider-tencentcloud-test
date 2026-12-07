# Online tests for tencentcloud_teo_ip_group_references_1207
# (DescribeIPGroupReferences, TEO v20220901).
#
# The data source is read-only and takes no override/mock: every assertion below
# is checked against the value returned by the real cloud API at apply time.
# Covered here: Read (id token, query inputs echoed back, references list shape
# and per-item fields) and Read repeatability (a second read of the same
# zone_id / group_id yields the same result).

run "query_ip_group_references" {
  command = apply

  # The state id is a random token generated at read time, never empty.
  assert {
    condition     = data.tencentcloud_teo_ip_group_references_1207.example.id != ""
    error_message = "id should be a non-empty random token generated at read time"
  }

  # The Required query inputs must be echoed back from the config.
  assert {
    condition     = data.tencentcloud_teo_ip_group_references_1207.example.zone_id == var.zone_id
    error_message = "zone_id should be the queried site ID, got ${data.tencentcloud_teo_ip_group_references_1207.example.zone_id}"
  }

  assert {
    condition     = data.tencentcloud_teo_ip_group_references_1207.example.group_id == var.group_id
    error_message = "group_id should be the queried IP group ID, got ${data.tencentcloud_teo_ip_group_references_1207.example.group_id}"
  }

  # references is a Computed list; an IP group with no reference is a valid
  # (empty) result, so only its type/readability is asserted.
  assert {
    condition     = can(length(data.tencentcloud_teo_ip_group_references_1207.example.references))
    error_message = "references should be a readable list returned by DescribeIPGroupReferences"
  }

  # Every returned reference belongs to the queried site (real cloud echo).
  assert {
    condition = alltrue([
      for ref in data.tencentcloud_teo_ip_group_references_1207.example.references :
      ref.zone_id == var.zone_id
    ])
    error_message = "every returned reference should carry zone_id == ${var.zone_id}, got: ${jsonencode([for ref in data.tencentcloud_teo_ip_group_references_1207.example.references : ref.zone_id])}"
  }

  # Every reference must identify the referencing entity (documented enum root
  # prefix WebSec. / DDoS. plus a non-empty entity identifier).
  assert {
    condition = alltrue([
      for ref in data.tencentcloud_teo_ip_group_references_1207.example.references :
      can(regex("^(WebSec|DDoS)\\.\\S+$", ref.entity_type))
    ])
    error_message = "every reference entity_type should be one of the documented WebSec.* / DDoS.* values, got: ${jsonencode([for ref in data.tencentcloud_teo_ip_group_references_1207.example.references : ref.entity_type])}"
  }

  assert {
    condition = alltrue([
      for ref in data.tencentcloud_teo_ip_group_references_1207.example.references :
      ref.entity_id != ""
    ])
    error_message = "every reference should carry a non-empty entity_id"
  }

  # Sub-entity fields are optional per entity type (DDoS.* rows leave them
  # empty), but whenever a sub-entity type is reported its identifier must be
  # readable as a string attribute.
  assert {
    condition = alltrue([
      for ref in data.tencentcloud_teo_ip_group_references_1207.example.references :
      can(ref.sub_entity_type) && can(ref.sub_entity_id) && can(ref.sub_entity_name)
    ])
    error_message = "sub_entity_type / sub_entity_id / sub_entity_name should always be readable on every reference"
  }

  # Two independent reads of the same (zone_id, group_id) must agree: the API
  # result is deterministic, only the random state id differs.
  assert {
    condition     = length(data.tencentcloud_teo_ip_group_references_1207.repeat.references) == length(data.tencentcloud_teo_ip_group_references_1207.example.references)
    error_message = "two reads of the same IP group should return the same number of references, got ${length(data.tencentcloud_teo_ip_group_references_1207.repeat.references)} vs ${length(data.tencentcloud_teo_ip_group_references_1207.example.references)}"
  }

  assert {
    condition     = data.tencentcloud_teo_ip_group_references_1207.repeat.id != ""
    error_message = "the second read should also produce a non-empty id token"
  }
}

run "requery_is_stable" {
  command = apply

  # A second apply re-runs Read against the real cloud: inputs and the result
  # set must stay identical (the state id token is regenerated each read).
  assert {
    condition     = data.tencentcloud_teo_ip_group_references_1207.example.id != ""
    error_message = "id should be a fresh non-empty token on re-query"
  }

  assert {
    condition     = data.tencentcloud_teo_ip_group_references_1207.example.zone_id == var.zone_id
    error_message = "zone_id should still be the queried site ID on re-query"
  }

  assert {
    condition     = data.tencentcloud_teo_ip_group_references_1207.example.group_id == var.group_id
    error_message = "group_id should still be the queried IP group ID on re-query"
  }

  assert {
    condition = alltrue([
      for ref in data.tencentcloud_teo_ip_group_references_1207.example.references :
      ref.zone_id == var.zone_id
    ])
    error_message = "the re-query should still return only references of site ${var.zone_id}"
  }
}

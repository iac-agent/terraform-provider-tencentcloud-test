#!/usr/bin/env bash
# Negative schema checks: runs `terraform validate` on each config under
# negatives/ and expects a non-zero exit with the matching Terraform core
# configuration error ("Missing required argument" for missing Required
# inputs, "a number is required" for a wrong-type int input). Core
# configuration errors cannot be captured by test run expect_failures, hence
# the command-line check.
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PLUGIN_DIR="${1:-/root/.terraform.d/plugins}"
OVERALL=0

check() {
  local dir="$1" name="$2" pattern="$3" out rc
  out="$(cd "$dir" && terraform init -backend=false -plugin-dir="$PLUGIN_DIR" >/dev/null 2>&1 && terraform validate -no-color 2>&1)"
  rc=$?
  if [[ $rc -ne 0 && "$out" == *"$pattern"* ]]; then
    echo "PASS $name: $(printf '%s' "$out" | tr '\n' ' ' | tr -s ' ' | cut -c1-300)"
  else
    echo "FAIL $name (rc=$rc): $(printf '%s' "$out" | tr '\n' ' ' | tr -s ' ' | cut -c1-300)"
    OVERALL=1
  fi
}

check "$SCRIPT_DIR/negatives/neg_instance_id"             neg_instance_id             "Missing required argument"
check "$SCRIPT_DIR/negatives/neg_snapshot_policy_name"   neg_snapshot_policy_name   "Missing required argument"
check "$SCRIPT_DIR/negatives/neg_backup_interval_type"   neg_backup_interval_type   "a number is required"
exit $OVERALL

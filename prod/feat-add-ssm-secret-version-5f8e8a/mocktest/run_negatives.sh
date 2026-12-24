#!/usr/bin/env bash
# Negative schema checks: runs `terraform validate` on each config under
# negatives/ and expects a non-zero exit with "Missing required argument"
# (Terraform core configuration errors cannot be captured by test run
# expect_failures, hence the command-line check).
set -u
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PLUGIN_DIR="${1:-/root/.terraform.d/plugins}"
OVERALL=0
for dir in "$SCRIPT_DIR"/negatives/*/; do
  base="$(basename "$dir")"
  name="$base"
  [[ "$name" == neg_* ]] || name="neg_$name"
  out="$(cd "$dir" && terraform init -backend=false -plugin-dir="$PLUGIN_DIR" >/dev/null 2>&1 && terraform validate -no-color 2>&1)"
  rc=$?
  if [[ $rc -ne 0 && "$out" == *"Missing required argument"* ]]; then
    echo "PASS $name: $(printf '%s' "$out" | tr '\n' ' ' | tr -s ' ' | cut -c1-300)"
  else
    echo "FAIL $name (rc=$rc): $(printf '%s' "$out" | tr '\n' ' ' | tr -s ' ' | cut -c1-300)"
    OVERALL=1
  fi
done
exit $OVERALL

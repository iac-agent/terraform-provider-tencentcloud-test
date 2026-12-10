#!/usr/bin/env bash
# Runs the negative (schema rejection) cases of this mocktest suite.
#
# A terraform test run block cannot assert Terraform-core configuration errors
# (`expect_failures` only accepts checkable objects such as variables, outputs,
# checks and preconditions), so the negatives are plain configurations
# validated with `terraform validate`. Each case passes when validate exits
# non-zero and its output contains the expected error text.
#
# tencentcloud_alb_zones has no Required argument at all (DescribeZones takes
# no Request parameter), so the negatives target the two schema properties the
# authoritative data does guarantee:
#   1. every response-only field is Computed-only (Zones -> zones);
#   2. the data source exposes no query input at all.
#
# Usage: ./run_negatives.sh        (from the mocktest directory)
set -u

root="$(cd "$(dirname "$0")" && pwd)"
plugin_dir="${PLUGIN_DIR:-/root/.terraform.d/plugins}"
rc=0

# name|expected substring in validate output
cases=(
  'neg_readonly_zones|Invalid Configuration for Read-Only Attribute'
  'neg_unsupported_argument|Unsupported argument'
)

for entry in "${cases[@]}"; do
  name="${entry%%|*}"
  expect="${entry#*|}"
  dir="$root/negatives/$name"
  (
    cd "$dir" || exit 1
    terraform init -backend=false -plugin-dir="$plugin_dir" >/dev/null 2>&1
    out="$(terraform validate 2>&1)"
    code=$?
    echo "=== $name (exit=$code)"
    echo "$out" | head -20
    flat="$(printf '%s' "$out" \
      | sed -e 's/\x1b\[[0-9;]*m//g' -e 's/│//g' \
      | tr '\n' ' ' | tr -s ' ')"
    if [ "$code" -ne 0 ] && printf '%s' "$flat" | grep -Fq "$expect"; then
      echo "RESULT $name PASS"
    else
      echo "RESULT $name FAIL (expected non-zero exit containing: $expect)"
      exit 1
    fi
  ) || rc=1
done

exit "$rc"

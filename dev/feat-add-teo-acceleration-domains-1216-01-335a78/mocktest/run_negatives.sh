#!/usr/bin/env bash
# Runs the negative (schema rejection) cases of this mocktest suite.
#
# Terraform test run blocks cannot assert Terraform-core configuration errors
# such as "Missing required argument" (expect_failures only accepts checkable
# objects), so the negatives are plain configurations validated with
# `terraform validate` instead. Each case passes when validate exits non-zero
# and its output contains the expected error text.
#
# Usage: ./run_negatives.sh        (from the mocktest directory)
set -u

root="$(cd "$(dirname "$0")" && pwd)"
plugin_dir="${PLUGIN_DIR:-/root/.terraform.d/plugins}"
rc=0

# name|expected substring in validate output
cases=(
  "neg_missing_required_zone_id|Missing required argument"
  "neg_filters_missing_values|attribute \"values\""
)

for entry in "${cases[@]}"; do
  name="${entry%%|*}"
  expect="${entry#*|}"
  dir="$root/negatives/$name"
  cp "$root/versions.tf" "$dir/versions.tf"
  (
    cd "$dir" || exit 1
    terraform init -backend=false -plugin-dir="$plugin_dir" >/dev/null 2>&1
    out="$(terraform validate 2>&1)"
    code=$?
    echo "=== $name (exit=$code)"
    echo "$out" | head -20
    flat="$(printf '%s' "$out" | sed -e 's/\x1b\[[0-9;]*m//g' | tr '\n' ' ')"
    if [ "$code" -ne 0 ] && printf '%s' "$flat" | grep -Fq "$expect"; then
      echo "RESULT $name PASS"
    else
      echo "RESULT $name FAIL (expected non-zero exit containing: $expect)"
      rc=1
    fi
  )
done

exit "$rc"

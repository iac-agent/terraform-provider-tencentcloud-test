#!/usr/bin/env bash
# Runs the negative (schema rejection) cases of this mocktest suite.
#
# Terraform test run blocks cannot assert Terraform-core configuration errors
# such as "Missing required argument" (expect_failures only accepts checkable
# objects, and the address cannot be <resource>.<attr>), so the negatives are
# plain configurations validated with `terraform validate` instead. Each case
# passes when validate exits non-zero and its output contains the expected
# error text.
#
# Usage: ./run_negatives.sh        (from the mocktest directory)
# Set TERRAFORM to use a specific terraform binary (default: terraform or the
# one next to the suite if provided).
set -u

root="$(cd "$(dirname "$0")" && pwd)"
plugin_dir="${PLUGIN_DIR:-/root/.terraform.d/plugins}"
tf_bin="${TERRAFORM:-terraform}"
rc=0

# name|expected substring in validate output
cases=(
  "neg_id|Missing required argument"
)

for entry in "${cases[@]}"; do
  name="${entry%%|*}"
  expect="${entry#*|}"
  dir="$root/negatives/$name"
  cp "$root/versions.tf" "$dir/versions.tf"
  (
    cd "$dir" || exit 1
    "$tf_bin" init -backend=false -plugin-dir="$plugin_dir" >/dev/null 2>&1
    out="$("$tf_bin" validate 2>&1)"
    code=$?
    echo "=== $name (exit=$code)"
    echo "$out" | head -20
    if [ "$code" -ne 0 ] && printf '%s' "$out" | grep -Fq "$expect"; then
      echo "RESULT $name PASS"
    else
      echo "RESULT $name FAIL (expected non-zero exit containing: $expect)"
      rc=1
    fi
  )
done

exit "$rc"

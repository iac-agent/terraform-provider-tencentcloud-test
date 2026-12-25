#!/usr/bin/env bash
# Runs the negative (schema rejection) cases of this mocktest suite.
# Missing Required arguments are Terraform-core configuration errors that
# `expect_failures` cannot capture, so each case is a plain configuration
# validated with `terraform validate` and passes when validate exits non-zero
# and its output contains "Missing required argument".
set -u

root="$(cd "$(dirname "$0")" && pwd)"
plugin_dir="${PLUGIN_DIR:-/root/.terraform.d/plugins}"
rc=0

cases=(
  "neg_cluster_id|Missing required argument"
  "neg_instance_name|Missing required argument"
)

for entry in "${cases[@]}"; do
  name="${entry%%|*}"
  expect="${entry#*|}"
  dir="$root/negatives/$name"
  cp "$root/versions.tf" "$dir/versions.tf"
  (
    cd "$dir" || exit 1
    terraform init -backend=false -plugin-dir="$plugin_dir" >/dev/null 2>&1
    out="$(terraform validate -no-color 2>&1)"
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

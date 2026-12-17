#!/usr/bin/env bash
# Negative (schema rejection) cases for tencentcloud_teo_acceleration_domains_1216_03.
# Terraform core "Missing required argument" errors cannot be captured by
# expect_failures, so each case is validated with `terraform validate` and
# passes when validate exits non-zero with the expected error text.
set -u

root="$(cd "$(dirname "$0")" && pwd)"
plugin_dir="${PLUGIN_DIR:-/root/.terraform.d/plugins}"
rc=0

cases=(
  "neg_missing_required_zone_id|argument \"zone_id\" is required"
  "neg_missing_required_filter_name|attribute \"name\" is required"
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
    flat="$(printf '%s' "$out" | sed -e 's/\x1b\[[0-9;]*m//g' -e 's/│/ /g' | tr '\n' ' ' | tr -s ' ')"
    echo "=== $name (exit=$code)"
    echo "$out" | head -20
    if [ "$code" -ne 0 ] && printf '%s' "$flat" | grep -Fq "$expect"; then
      echo "RESULT $name PASS"
    else
      echo "RESULT $name FAIL (expected non-zero exit containing: $expect)"
      rc=1
    fi
  )
done

exit "$rc"

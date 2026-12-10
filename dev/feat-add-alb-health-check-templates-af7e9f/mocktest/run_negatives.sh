#!/usr/bin/env bash
# Runs the negative (schema rejection) cases of this mocktest suite.
#
# Terraform test run blocks cannot assert Terraform-core configuration errors
# such as `Missing required argument` / `attribute "x" is required`
# (expect_failures only accepts checkable objects, and it cannot address
# `<data source>.<attr>`), so the negatives are plain configurations validated
# with `terraform validate` instead. Each case passes when validate exits
# non-zero and its output contains the expected error text.
#
# Both top-level arguments of tencentcloud_alb_health_check_templates are
# Optional; the only Required attributes in the authoritative data are the two
# children of the filter object (name / values), so those are the negatives.
#
# Usage: ./run_negatives.sh        (from the mocktest directory)
set -u

root="$(cd "$(dirname "$0")" && pwd)"
plugin_dir="${PLUGIN_DIR:-/root/.terraform.d/plugins}"
rc=0

# name|expected substring in validate output
cases=(
  'neg_filters_name|attribute "name" is required'
  'neg_filters_values|attribute "values" is required'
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
    # Terraform wraps long diagnostic lines and colours them, so the output is
    # compared after stripping ANSI escapes / box drawing characters and
    # squeezing whitespace (a wrapped message would otherwise never match).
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

#!/usr/bin/env bash
# Runs the negative (schema rejection) cases of this mocktest suite.
#
# Terraform test run blocks cannot assert Terraform-core configuration errors
# such as "Missing required argument" (expect_failures only accepts checkable
# objects), so the negatives are plain configurations validated with
# `terraform validate` instead. Each case passes when validate exits non-zero
# and its output contains the expected error text.
#
# Note: every top-level argument of tencentcloud_alb_health_check_template is
# Optional (Create accepts the whole template as a set of optional fields), so
# the only Required children in the authoritative data are the nested tag
# object's tag_key / tag_value. For a nested object Terraform reports
# `Incorrect attribute value type ... attribute "tag_key" is required` rather
# than the top-level `Missing required argument` wording; both mean the same
# schema rejection.
#
# Usage: ./run_negatives.sh        (from the mocktest directory)
set -u

root="$(cd "$(dirname "$0")" && pwd)"
plugin_dir="${PLUGIN_DIR:-/root/.terraform.d/plugins}"
rc=0

# name|expected substring in validate output
cases=(
  'neg_missing_required_tag_key|attribute "tag_key" is required'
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
    # squeezing whitespace (the wrapped message would otherwise never match).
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

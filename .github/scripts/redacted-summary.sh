#!/usr/bin/env bash
set -euo pipefail

output_file="$1"
heading="$2"

{
  echo "### $heading"
  echo
} >> "$GITHUB_STEP_SUMMARY"

if [ ! -f "$output_file" ]; then
  echo "_No output produced. See the run._" >> "$GITHUB_STEP_SUMMARY"
  exit 0
fi

run_url=$(grep -oE 'https://app\.terraform\.io/app/[A-Za-z0-9_./-]*runs/run-[A-Za-z0-9]+' "$output_file" | head -1 || true)

if [ -n "$run_url" ]; then
  {
    echo "[Full run in HCP Terraform]($run_url)"
    echo
  } >> "$GITHUB_STEP_SUMMARY"
fi

allowlisted=$(mktemp)
grep -E '^(Apply complete|Plan:|No changes|Error:)' "$output_file" > "$allowlisted" 2>/dev/null || true
grep -E '^[[:space:]]+# [^ ]+ (will be|must be)' "$output_file" >> "$allowlisted" 2>/dev/null || true

if grep -qiE 'AccountKey=|SharedAccessKey|Password=|AVNS_|InstrumentationKey=|BEGIN [A-Z ]*PRIVATE KEY|client_secret|api_token|[A-Za-z0-9+/]{60,}={0,2}' "$allowlisted"; then
  echo "_Summary withheld: the redaction check matched. See HCP Terraform._" >> "$GITHUB_STEP_SUMMARY"
  exit 0
fi

sort -o "$allowlisted" "$allowlisted"

{
  echo '```'
  head -c 50000 "$allowlisted"
  echo '```'
  echo
  echo "Counts and resource addresses only. The full output stays in HCP Terraform."
} >> "$GITHUB_STEP_SUMMARY"

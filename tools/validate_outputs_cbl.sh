#!/usr/bin/env bash
set -euo pipefail

COBOL_FILE="${1:-generated/mega_syntax_exerciser_cbl.cbl}"
REPORT_FILE="${2:-validation/coverage_report_cbl.json}"

if [[ ! -f "$COBOL_FILE" ]]; then
  echo "Missing COBOL file: $COBOL_FILE" >&2
  exit 1
fi

if [[ ! -f "$REPORT_FILE" ]]; then
  echo "Missing coverage report: $REPORT_FILE" >&2
  exit 1
fi

line_count="$(wc -l < "$COBOL_FILE" | tr -d '[:space:]')"
sha256_file="$(shasum -a 256 "$COBOL_FILE" | awk '{print $1}')"
sha256_report="$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["sha256"])' "$REPORT_FILE")"

echo "COBOL file: $COBOL_FILE"
echo "Line count: $line_count"
echo "SHA256 (file):   $sha256_file"
echo "SHA256 (report): $sha256_report"

if [[ "$sha256_file" != "$sha256_report" ]]; then
  echo "SHA mismatch between generated file and report" >&2
  exit 1
fi

if [[ "$line_count" -lt 1000000 ]]; then
  echo "Line count is below one million" >&2
  exit 1
fi

echo "Validation passed"

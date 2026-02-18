#!/bin/bash

set -euo pipefail

PDF="$1"

if [[ -z "${PDF:-}" ]]; then
  echo "Usage: $0 <input.pdf>"
  exit 1
fi

if [[ ! -f "$PDF" ]]; then
  echo "Error: PDF file not found: $PDF"
  exit 1
fi

BASENAME="$(basename "$PDF" .pdf)"
TXT_FILE="$(mktemp)"
OUT_JSON="${BASENAME}.json"

# 1. Convert PDF -> text (layout preserved)
pdftotext -layout "$PDF" "$TXT_FILE"

# 2. Parse text -> JSON
awk '
BEGIN {
  first = 1
  print "["
}

# Skip headers, empty lines, page breaks
/^[[:space:]]*$/ { next }
/^SNo/ { next }
/^\f/ { next }

{
  name    = substr($0, 8, 25)
  email   = substr($0, 34, 45)
  title   = substr($0, 80, 45)
  company = substr($0, 126)

  gsub(/^[ \t]+|[ \t]+$/, "", name)
  gsub(/^[ \t]+|[ \t]+$/, "", email)
  gsub(/^[ \t]+|[ \t]+$/, "", title)
  gsub(/^[ \t]+|[ \t]+$/, "", company)

  if (email ~ /@/ && name != "") {
    gsub(/"/, "", name)
    gsub(/"/, "", title)
    gsub(/"/, "", company)
    gsub(/"/, "", email)

    if (!first) print ","
    first = 0

    print "  {"
    print "    \"name\": \"" name "\","
    print "    \"title\": \"" title "\","
    print "    \"company\": \"" company "\","
    print "    \"email\": \"" email "\""
    print "  }"
  }
}

END {
  print "\n]"
}
' "$TXT_FILE" > "$OUT_JSON"

rm -f "$TXT_FILE"

echo "Created: $OUT_JSON"


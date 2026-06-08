#!/usr/bin/env bash
# End-to-end smoke test for the Aquatopos backend.
#
# Usage:
#   ./smoke_test.sh <base_url_without_trailing_slash> <api_key>
#
# Example:
#   ./smoke_test.sh https://example.com/aquatopos secret123

set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <base_url> <api_key>" >&2
  exit 1
fi

BASE="$1"
KEY="$2"

echo "== 1. read.php (initial state — exists:false is normal if no ESP32 has called yet)"
curl -fsS "$BASE/read.php"
echo

echo "== 2. s1.php with valid key — expect 'ok'"
curl -fsS "$BASE/s1.php?key=$KEY"
echo

echo "== 3. read.php — expect status=1"
curl -fsS "$BASE/read.php"
echo

echo "== 4. s0.php with valid key — expect 'ok'"
curl -fsS "$BASE/s0.php?key=$KEY"
echo

echo "== 5. read.php — expect status=0"
curl -fsS "$BASE/read.php"
echo

echo "== 6. s1.php with WRONG key — expect HTTP 403"
http_code=$(curl -s -o /dev/null -w "%{http_code}" "$BASE/s1.php?key=wrong_key")
if [[ "$http_code" == "403" ]]; then
  echo "OK (got 403)"
else
  echo "FAIL: expected 403, got $http_code" >&2
  exit 1
fi

echo
echo "All checks passed."

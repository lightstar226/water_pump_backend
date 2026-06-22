#!/usr/bin/env bash
# Network Solutions hosting diagnostic — Aquatopos backend.
#
# Run this when topomurachi.com appears to be hung. Output is formatted
# to paste directly into a support ticket.
#
# Usage:   bash diagnose_hosting.sh
# Output:  stdout, also captures latency for each layer.

set -u

DOMAIN="topomurachi.com"
ENDPOINT="https://${DOMAIN}/aquatopos/read.php"
TIMEOUT=15

echo "========================================"
echo "Aquatopos hosting diagnostic"
echo "Run at: $(date -u +'%Y-%m-%d %H:%M:%S UTC')"
echo "Target: ${ENDPOINT}"
echo "========================================"
echo ""

echo "--- 1. DNS resolution ---"
if dig +short "$DOMAIN" A 2>/dev/null | head -3 || nslookup "$DOMAIN" 2>/dev/null | grep -A1 "Name:" ; then
    echo "OK"
else
    echo "FAILED"
fi
echo ""

echo "--- 2. TCP connection to port 443 ---"
if timeout 5 bash -c "</dev/tcp/${DOMAIN}/443" 2>/dev/null; then
    echo "OK — port 443 reachable"
else
    echo "FAILED — cannot open TCP connection"
fi
echo ""

echo "--- 3. TLS handshake ---"
TLS_OUT=$(timeout 10 openssl s_client -connect "${DOMAIN}:443" -servername "${DOMAIN}" </dev/null 2>&1 | grep -E "Verify return code|Protocol|Cipher")
if [ -n "$TLS_OUT" ]; then
    echo "OK"
    echo "$TLS_OUT"
else
    echo "FAILED — TLS handshake did not complete"
fi
echo ""

echo "--- 4. HTTP request with ${TIMEOUT}s timeout ---"
HTTP_OUT=$(curl -sS -o /tmp/aqua_body.$$ -w "HTTP %{http_code} | time_total=%{time_total}s | time_connect=%{time_connect}s | time_appconnect=%{time_appconnect}s | time_starttransfer=%{time_starttransfer}s\n" \
    --max-time $TIMEOUT \
    "$ENDPOINT" 2>&1)
HTTP_EXIT=$?
echo "$HTTP_OUT"
if [ $HTTP_EXIT -eq 0 ]; then
    echo "Body: $(head -c 200 /tmp/aqua_body.$$ 2>/dev/null)"
else
    echo "curl exited with code $HTTP_EXIT (28=timeout)"
fi
rm -f /tmp/aqua_body.$$
echo ""

echo "--- 5. Three sequential HTTP attempts ---"
for i in 1 2 3; do
    T=$(date +"%H:%M:%S")
    R=$(curl -sS -o /dev/null -w "%{http_code} in %{time_total}s" --max-time $TIMEOUT "$ENDPOINT" 2>&1)
    if [ $? -ne 0 ]; then
        echo "[$T] Attempt $i: TIMEOUT after ${TIMEOUT}s"
    else
        echo "[$T] Attempt $i: $R"
    fi
done
echo ""

echo "========================================"
echo "Diagnosis summary"
echo "========================================"
echo ""
echo "If steps 1-3 succeed but step 4-5 time out:"
echo "  → Network/TLS layer OK, but Apache/PHP/MySQL on the server is hung"
echo "  → Open ticket with Network Solutions, paste this entire output"
echo ""
echo "If step 2 or 3 fail:"
echo "  → Lower layer issue (server down, firewall, cert)"
echo "  → Still a Network Solutions issue, paste this output"
echo ""
echo "If everything succeeds (step 4 returns HTTP 200 with JSON):"
echo "  → Hosting is healthy. Issue is elsewhere."

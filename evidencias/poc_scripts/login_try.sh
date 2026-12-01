#!/usr/bin/env bash
# PoC helper: envía un intento de login (Next.js Server Action no-JS) a YogurJS
# Uso: ./login_try.sh "email" "password" [cookiejar]
# Imprime: codigo HTTP, Location, Set-Cookie y mensaje de error (si lo hay).
B="https://yogurjs.iti922.tusandbox.com"
AID="602b7589653bfeea4d5d49aed277d97d83c7dd3741"
KEY="k30f7f58636d8737884738751112f8f71"
EMAIL="$1"; PASS="$2"; JAR="${3:-/dev/null}"
resp=$(curl -sk -D - "$B/login" --max-time 15 -c "$JAR" \
  -F '$ACTION_REF_1=' \
  -F "\$ACTION_1:0={\"id\":\"$AID\",\"bound\":\"\$@1\"}" \
  -F '$ACTION_1:1=["$undefined"]' \
  -F "\$ACTION_KEY=$KEY" \
  --form-string "email=$EMAIL" \
  --form-string "password=$PASS")
echo "--- email='$EMAIL' password='$PASS' ---"
echo "$resp" | grep -iE '^HTTP/|^location:|^set-cookie:|x-action-redirect' | sed 's/\r//'
err=$(echo "$resp" | grep -oE '"error":"[^"]*"' | head -1)
[ -n "$err" ] && echo "APP_ERROR: $err" || echo "APP_ERROR: (ninguno)"

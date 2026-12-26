#!/bin/bash
# Run the release from a private check image, never from the live VM.
set -euo pipefail
umask 077
cd "$HOME/Rewire"
root=$PWD
release=$root/incoming/r40
check=$release/check
mkdir -p "$check"
test ! -e incoming/r15/node-data/web-chat-access.txt
test -f incoming/r15/check/Check.image
if pgrep -f '^.*/pharo[^ ]* .*[/ ]Check.image ' >/dev/null; then
    echo 'Check.image is already running' >&2
    exit 1
fi
if ss -lntH '( sport = :47667 or sport = :47668 )' | grep -q .; then
    echo 'Staging ports in use' >&2
    exit 1
fi
# Only the server itself can reach the temporary endpoint.
sed -e 's/192.168.1.11:47664 ssl/192.168.1.11:47668 ssl/' \
    -e 's/127.0.0.1:47665/127.0.0.1:47667/' \
    -e 's/allow 192.168.1.0\/24;/allow 192.168.1.11;/' \
    -e "s@ tls/server.pem@ $root/nginx/tls/server.pem@g" \
    -e "s@include private/bridge.conf@include $root/nginx/private/bridge.conf@" \
    nginx/nginx.conf > "$check/nginx.conf"
mkdir -p "$check"/{logs,run,temp}
nginx=$root/nginx/sbin/nginx
"$nginx" -p "$check/" -c nginx.conf -t -q
cleanup() {
    if [[ -n ${front:-} ]]; then kill -QUIT "$front" 2>/dev/null || true; wait "$front" || true; fi
    if [[ -n ${back:-} ]]; then kill -TERM "$back" 2>/dev/null || true; wait "$back" || true; fi
}
trap cleanup EXIT
cd "$root/incoming/r15/check"
"$root/vm/pharo" --headless "$PWD/Check.image" eval --keepAlive \
  "| base | base := Smalltalk imageDirectory parent parent. Smalltalk compiler evaluate:(base/'r40'/'test-web-start.st') contents" \
  > "$check/cold.log" 2>&1 &
back=$!
for i in {1..480}; do
    kill -0 "$back"
    if ss -lntH 'sport = :47667' | grep -q '127.0.0.1:47667'; then break; fi
    sleep 1
done
hdr="$check/headers"
deny=$(curl --noproxy '*' -sS --max-time 5 -o /dev/null -w '%{http_code}' -H 'Host: 192.168.1.11:47664' -H 'X-Real-IP: 192.168.1.83' http://127.0.0.1:47667/)
test "$deny" = 403
"$nginx" -p "$check/" -c nginx.conf &
front=$!
for i in {1..30}; do
    kill -0 "$front"
    if ss -lntH 'sport = :47668' | grep -q '192.168.1.11:47668'; then break; fi
    sleep 0.1
done
probe() {
    local expected=$1 path=$2 actual
    shift 2
    actual=$(curl --noproxy '*' --max-time 12 -sS -o /dev/null -D "$hdr" -w '%{http_code}' \
      --cacert "$root/nginx/tls/rewire-ca.pem" \
      --connect-to 192.168.1.11:47664:192.168.1.11:47668 \
      "https://192.168.1.11:47664$path" "$@")
    echo "$path $actual (expected $expected)"
    test "$expected" = "$actual"
}
probe 200 /
probe 200 /manifest.webmanifest
probe 200 /node/sessions -H 'X-Rewire: node-sessions' -H 'X-Real-IP: 127.0.0.1' -H 'X-Rewire-Bridge: invalid'
grep -i '^X-Rewire-Chat-Scope: devices' "$hdr"
probe 403 /node/sessions -H 'X-Rewire: node-sessions' -H 'Origin: https://example.invalid'
probe 403 / -H 'Host: example.invalid'
for path in /health /agent /node/main /mcp /server.pem /tls/server.pem /tls/relay.key /private/bridge.conf; do probe 404 "$path"; done
echo 'PASS cold start, TLS, isolated routes, credential and forwarded peer checks'

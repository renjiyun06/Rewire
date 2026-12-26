#!/bin/sh
# Keep this include private. Never dump the expanded nginx config (-T).
set -eu
umask 077
cd "$(dirname "$0")"
mkdir -p private logs run temp
key=tls/relay.key
[ "$(wc -c < "$key")" -eq 64 ] && LC_ALL=C grep -qxE '[a-f0-9]{64}' "$key" || {
    echo 'Invalid Rewire bridge credential' >&2
    exit 1
}
tmp=$(mktemp private/bridge.XXXXXX)
trap 'rm -f -- "$tmp"' EXIT
{
    printf 'proxy_set_header X-Rewire-Bridge "'
    cat "$key"
    printf '";\n'
} > "$tmp"
mv -f -- "$tmp" private/bridge.conf
trap - EXIT

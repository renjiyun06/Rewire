#!/bin/sh
# Build branded PWA icons, Windows icons and the shared 42C animation together.
set -eu
cd "$(dirname "$0")"
node ../design/build-flow.cjs
python3 sync-session-web.py

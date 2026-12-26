#!/bin/sh
# The user's systemd directory contains links only. Do not restart Pharo.
set -eu
umask 077
root=$HOME/Rewire
rel=$root/incoming/r40
units=$HOME/.config/systemd/user
mkdir -p "$units/rewire.service.d"
case "${1:-}" in
  r40)
    main=$root/bin/rewire.service
    web=$root/nginx/rewire-web.service
    drop=$rel/50-object-invocations.conf
    "$root/nginx/sbin/nginx" -p "$root/nginx/" -c nginx.conf -t -q
    ;;
  r39)
    main=$rel/rollback/rewire.service
    web=$rel/rollback/rewire-web.service
    drop=$rel/rollback/50-object-invocations.conf
    ;;
  *) echo "Usage: $0 r40|r39" >&2; exit 2 ;;
esac
for f in "$main" "$web" "$drop"; do test -s "$f"; done
# Refuse to displace other local customizations.
check() {
    test ! -e "$1" || cmp -s "$1" "$2" || cmp -s "$1" "$3" || {
        echo "Unrecognized unit: $1" >&2; exit 1
    }
}
check "$units/rewire.service" "$root/bin/rewire.service" "$rel/rollback/rewire.service"
check "$units/rewire-web.service" "$root/nginx/rewire-web.service" "$rel/rollback/rewire-web.service"
check "$units/rewire.service.d/50-object-invocations.conf" "$rel/50-object-invocations.conf" "$rel/rollback/50-object-invocations.conf"
ln -sfnT "$main" "$units/rewire.service"
ln -sfnT "$web" "$units/rewire-web.service"
ln -sfnT "$drop" "$units/rewire.service.d/50-object-invocations.conf"
systemctl --user daemon-reload
systemctl --user show rewire.service rewire-web.service -p FragmentPath -p DropInPaths

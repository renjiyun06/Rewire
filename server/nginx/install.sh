#!/bin/bash
# Extract the Ubuntu package under Rewire. No root service or global sites.
set -euo pipefail
umask 077
src=$(cd "$(dirname "$0")" && pwd)
root=$HOME/Rewire
dest=$root/nginx
test "$src" != "$dest"
mkdir -p "$dest"/{sbin,packages}
chmod 700 "$dest" "$dest/sbin" "$dest/packages"
work=$(mktemp -d "$dest/packages/install.XXXXXX")
trap 'rm -rf -- "$work"' EXIT
cd "$work"
if [[ $# -eq 0 ]]; then
    apt-get download nginx
    packages=(nginx_*.deb)
    test "${#packages[@]}" -eq 1
    pkg=${packages[0]}
    test -s "$pkg"
elif [[ $# -eq 1 && $1 = --cached ]]; then
    (cd "$dest" && sha256sum -c packages/SHA256SUMS)
    pkg=$(awk 'NR==1 {print $2}' "$dest/packages/SHA256SUMS")
    pkg="$dest/$pkg"
else
    echo 'Usage: install.sh [--cached]' >&2; exit 2
fi
test "$(dpkg-deb -f "$pkg" Package)" = nginx
dpkg-deb -x "$pkg" extracted
extracted/usr/sbin/nginx -v
if [[ $# -eq 0 ]]; then
    install -m 600 "$pkg" "$dest/packages/"
    (cd "$dest" && sha256sum "packages/$pkg" > packages/SHA256SUMS)
fi
install -m 600 extracted/usr/share/doc/nginx/copyright "$dest/packages/"
install -m 700 extracted/usr/sbin/nginx "$dest/sbin/nginx.new"
mv -fT "$dest/sbin/nginx.new" "$dest/sbin/nginx"
install -m 600 "$src"/{nginx.conf,rewire-web.service,prepare.sh} "$dest/"
sh "$dest/prepare.sh"
"$dest/sbin/nginx" -p "$dest/" -c nginx.conf -t

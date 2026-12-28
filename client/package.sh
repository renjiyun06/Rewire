#!/usr/bin/env bash
# Build both clients on Ubuntu amd64. Archiving is a separate, offline step.
set -euo pipefail
umask 077
client=$(cd -- "$(dirname -- "$0")" && pwd -P)
root=$(dirname "$client")
out="$client/out"
cache="$out/cache/ubuntu-amd64"
release="$client/packaging/release.py"
export LC_ALL=C.UTF-8
usage() {
    cat <<'HELP'
Usage: ./client/package.sh [--test]
       ./client/package.sh --archive <build-directory>
       ./client/package.sh --check
Build the Windows EXE, Ubuntu DEB and SHA256SUMS in client/out/.
--test     Run the Linux and shared-core tests and exercise the archive checks.
--archive  Verify an existing pair and create releases/<version>/ without overwriting.
--check    Verify the current release, including its local download page.
No command changes the service, the running agent or the live download.
HELP
}
case "${1:-}" in
    -h|--help) usage; exit 0 ;;
    --check)   [[ $# == 1 ]] || { usage >&2; exit 2; } ;;
    --archive) [[ $# == 2 ]] || { usage >&2; exit 2; } ;;
    --test)    [[ $# == 1 ]] || { usage >&2; exit 2; } ;;
    '')        [[ $# == 0 ]] || { usage >&2; exit 2; } ;;
    *) usage >&2; exit 2 ;;
esac

[[ $(uname -m) == x86_64 ]] || { echo "Requires Ubuntu amd64" >&2; exit 1; }
if [[ ${1:-} == --check ]]; then
    exec python3 -B "$release" check
fi
mkdir -p "$out"
exec 9>"$out/.package.lock"
flock -n 9 || { echo "Another packaging job is running" >&2; exit 1; }
if [[ ${1:-} == --archive ]]; then
    exec python3 -B "$release" archive "$2"
fi
for tool in rustup python3 curl rsync tar dpkg-deb objdump cc; do
    command -v "$tool" >/dev/null || { echo "Missing command: $tool" >&2; exit 1; }
done
version=$(python3 -B "$release" version)
echo "Building Rewire Agent $version for Ubuntu and Windows"
win=x86_64-pc-windows-gnu
lin=x86_64-unknown-linux-musl
host=x86_64-unknown-linux-gnu
export RUSTUP_HOME="$cache/rustup" CARGO_HOME="$cache/cargo"
export RUSTUP_TOOLCHAIN=1.100.1 RUSTUP_NO_UPDATE_CHECK=1
export CARGO_BUILD_JOBS="${CARGO_BUILD_JOBS:-4}"
toolchain="$RUSTUP_HOME/toolchains/$RUSTUP_TOOLCHAIN-$host"
mkdir -p "$CARGO_HOME"
if [[ ! -x "$toolchain/bin/rustc" || ! -d "$toolchain/lib/rustlib/$win/lib" || ! -d "$toolchain/lib/rustlib/$lin/lib" ]]; then
    rustup toolchain install "$RUSTUP_TOOLCHAIN" --profile minimal --no-self-update --target "$win" --target "$lin"
fi
python3 -B "$client/packaging/prepare.py" "$cache"
lock=$(sha256sum "$client/packaging/mingw-noble-amd64.sha256")
export PATH="$toolchain/bin:$cache/mingw-${lock:0:16}/usr/bin:$PATH"
export RUSTC="$toolchain/bin/rustc"
export CARGO_TARGET_X86_64_PC_WINDOWS_GNU_LINKER=x86_64-w64-mingw32-gcc-posix
export CARGO_TARGET_X86_64_UNKNOWN_LINUX_MUSL_LINKER="$toolchain/lib/rustlib/$host/bin/rust-lld"

# Use a clean source snapshot. Never copy the live image or web gateway.
stage=$(mktemp -d "$out/.build.XXXXXXXX")
cleanup() {
    if [[ $stage == "$out"/.build.???????? && -d "$stage" && ! -L "$stage" ]]; then
        rm -r --one-file-system -- "$stage"
    fi
}
trap cleanup EXIT
rsync -a --exclude=/out/ --exclude=/target/ --exclude=/releases/ --exclude=.git/ "$client/" "$stage/client/"
cp -a "$root/design" "$stage/"
# Only the public trust anchor. The gateway configuration and keys stay outside the build.
install -Dm0600 "$root/server/nginx/public/rewire-ca.pem" "$stage/server/nginx/public/rewire-ca.pem"
cd "$stage/client"
mkdir -p out/build-rust "$stage/packages"
tar -xzf "$cache/downloads/rune.tar.gz" -C out/build-rust --no-same-owner
rune=rune-6df64091da05baec40e37acff4fcc251d8a0d827
echo "44a8041d4d22d601b59a6998c28325bae6e053041bb9e5986d9ceff855bef94f  out/build-rust/$rune/crates/rune-el/src/runtime_pods/titlebar/caption/buttons.rs" | sha256sum -c -
[[ $(python3 -B packaging/release.py version) == "$version" ]]
cargo metadata --locked --no-deps --format-version 1 | python3 -c 'import json, sys
items = {p["name"]: p["version"] for p in json.load(sys.stdin)["packages"]}
if any(items.get(k) != sys.argv[1] for k in ("rewire-agent","rewire-core","rewire-agent-linux")):
    raise SystemExit("Cargo package versions disagree with client/VERSION")' "$version"

# Avoid embedding the builder's home in diagnostics. Cargo separates encoded flags
# with a unit separator so a checkout under a path with spaces also works.
export CARGO_ENCODED_RUSTFLAGS="--remap-path-prefix=$root=rewire"$'\x1f'"--remap-path-prefix=$CARGO_HOME=cargo"
export CARGO_TARGET_DIR="$cache/linux-target"
if [[ ${1:-} == --test ]]; then
    mkdir "$stage/test-home" "$stage/tmp"
    rustc --edition=2024 -C debuginfo=0 tests/support/stdio.rs -o "$stage/stdio"
    HOME="$stage/test-home" TMPDIR="$stage/tmp" REWIRE_TEST_STDIO="$stage/stdio" \
        nice -n 12 cargo test --locked --release --target "$lin" -p rewire-agent-linux -p rewire-core -- --test-threads=1
fi
nice -n 12 cargo build --locked --profile dist --target "$lin" -p rewire-agent-linux
deb="$stage/packages/rewire-agent_${version}_amd64.deb"
python3 -B packaging/ubuntu/package.py "$CARGO_TARGET_DIR/$lin/dist/rewire-agent-linux" "$version" "$deb"
dpkg-deb -x "$deb" "$stage/unpacked"
[[ $("$stage/unpacked/usr/bin/rewire-agent" --version) == "Rewire Agent $version" ]] || { echo "Unexpected DEB version" >&2; exit 1; }

export CARGO_TARGET_DIR="$cache/windows-target"
# Keep the PE linker timestamp independent of the wall clock.
CARGO_ENCODED_RUSTFLAGS+=$'\x1f-Clink-arg=-Wl,--no-insert-timestamp'
nice -n 12 cargo build --locked --profile dist --target "$win" -p rewire-agent
install -m 0600 "$CARGO_TARGET_DIR/$win/dist/rewire-agent.exe" "$stage/packages/Rewire-Agent-v$version-Windows-x64.exe"
cd "$stage/packages"
sha256sum *.exe *.deb > SHA256SUMS
python3 -B "$stage/client/packaging/release.py" verify "$stage/packages"
if [[ ${1:-} == --test ]]; then
    python3 -B "$stage/client/packaging/check_archive.py" "$stage/packages"
fi
dest="$out/$(date +%Y%m%d-%H%M%S-%3N)"
mv --no-clobber -T -- "$stage/packages" "$dest"
[[ ! -e "$stage/packages" ]] || { echo "Output already exists: $dest" >&2; exit 1; }
printf 'Built %s\n' "$dest"

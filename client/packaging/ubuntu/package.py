"""Create an inert Ubuntu amd64 package on a build host, without root or dpkg."""
import argparse
import gzip
import hashlib
import io
import os
from pathlib import Path, PurePosixPath
import re
import struct
import tarfile

HERE = Path(__file__).resolve().parent
EPOCH = int(os.environ.get("SOURCE_DATE_EPOCH", "0"))


def check_elf(data):
    if data[:6] != b"\x7fELF\x02\x01" or struct.unpack_from("<H", data, 18)[0] != 62:
        raise ValueError("Expected an ELF64 little-endian x86-64 executable")
    table = struct.unpack_from("<Q", data, 32)[0]
    size, count = struct.unpack_from("<HH", data, 54)
    if not count or size < 56 or table + count * size > len(data):
        raise ValueError("Invalid program header table")
    kinds = {struct.unpack_from("<I", data, table + size * i)[0] for i in range(count)}
    if 1 not in kinds or 3 in kinds:
        raise ValueError("Expected self-contained executable without PT_INTERP")


def archive(files):
    """Sorted tar with explicit POSIX permissions, independent of the host OS."""
    buf = io.BytesIO()
    directories = {'.'}
    for name in files:
        directories.update(map(str, PurePosixPath(name).parents))
    with tarfile.open(mode="w", fileobj=buf, format=tarfile.USTAR_FORMAT) as output:
        for name in sorted(directories | set(files)):
            entry = tarfile.TarInfo("." if name == "." else "./" + name)
            entry.uname = entry.gname = "root"
            entry.mtime = EPOCH
            if name in directories:
                entry.type = tarfile.DIRTYPE
                entry.mode = 0o755
                output.addfile(entry)
            else:
                data, entry.mode = files[name]
                entry.size = len(data)
                output.addfile(entry, io.BytesIO(data))
    return gzip.compress(buf.getvalue(), compresslevel=9, mtime=EPOCH)


def member(name, data):
    header = f"{name:<16}{EPOCH:<12}{0:<6}{0:<6}{'100644':<8}{len(data):<10}" + chr(96) + "\n"
    if len(header) != 60:
        raise ValueError("ar member exceeds header bounds")
    return header.encode("ascii") + data + (b"\n" if len(data) % 2 else b"")


def package(binary, version):
    if not re.fullmatch(r"\d+\.\d+\.\d+", version) or version.encode() not in binary:
        raise ValueError("Version missing from agent")
    check_elf(binary)
    def content(name):
        return (HERE / name).read_text(encoding="utf-8").encode()
    files = {
        "usr/bin/rewire-agent": (binary, 0o755),
        "usr/lib/systemd/user/rewire-agent.service": (content("rewire-agent.service"), 0o644),
        "usr/share/doc/rewire-agent/README": (content("README"), 0o644),
    }
    size = sum((len(data) + 1023) // 1024 for data, _ in files.values())
    control = f"""Package: rewire-agent
Version: {version}
Architecture: amd64
Maintainer: Rewire <rewire@localhost>
Section: utils
Priority: optional
Installed-Size: {size}
Description: Rewire headless execution node
 Runs Codex or Pi locally. Includes an optional systemd user unit.
 Install and authenticate the selected executor separately before starting the node.
"""
    sums = "".join(f"{hashlib.md5(data, usedforsecurity=False).hexdigest()}  {key}\n"
                   for key, (data, _) in sorted(files.items()))
    metadata = archive({"control": (control.encode(), 0o644), "md5sums": (sums.encode(), 0o644)})
    return (b"!<arch>\n" + member("debian-binary", b"2.0\n")
            + member("control.tar.gz", metadata) + member("data.tar.gz", archive(files)))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("binary", type=Path)
    parser.add_argument("version")
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    payload = package(args.binary.read_bytes(), args.version)
    with args.output.open("xb") as stream:
        stream.write(payload)

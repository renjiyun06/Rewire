"""Verify a Rewire build and archive exactly the validated pair, without deploying it."""
import argparse
import hashlib
import io
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import tarfile
import tempfile
import tomllib

from ubuntu.package import check_elf

HERE = Path(__file__).resolve().parent
CLIENT = HERE.parent
ROOT = CLIENT.parent
DESIGN = ROOT / "design" / "generated"
PAGE = HERE / "release"
SUMS = "SHA256SUMS"


def require(ok, message):
    if not ok:
        raise ValueError(message)


def version():
    v = (CLIENT / "VERSION").read_text(encoding="utf-8-sig").strip()
    require(re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", v), "Invalid client/VERSION")
    require(all(int(n) <= 65535 for n in v.split(".")), "Version exceeds Windows field size")
    cargo = tomllib.loads((CLIENT / "Cargo.toml").read_text(encoding="utf-8"))
    lock = tomllib.loads((CLIENT / "Cargo.lock").read_text(encoding="utf-8"))
    names = {"rewire-agent", "rewire-agent-linux", "rewire-core"}
    packages = {(p["name"], p["version"]) for p in lock["package"] if p["name"] in names}
    require(cargo["workspace"]["package"]["version"] == v, "Check Cargo.toml version")
    require(packages == {(n, v) for n in names}, "Check Cargo.lock workspace versions")
    title = (CLIENT / "使用说明.txt").read_text(encoding="utf-8-sig").splitlines()[0]
    require(title.startswith(f"Rewire Agent v{v} "), "Check client/使用说明.txt version")
    return v


def names(v):
    return f"Rewire-Agent-v{v}-Windows-x64.exe", f"rewire-agent_{v}_amd64.deb"


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def verify_windows(path, v):
    data = path.read_bytes()
    off = struct.unpack_from("<I", data, 60)[0]
    require(data[:2] == b"MZ" and data[off:off+6] == b"PE\0\0\x64\x86", "Expected x64 PE")
    require(struct.unpack_from("<H", data, off+24)[0] == 0x20b and
            struct.unpack_from("<H", data, off+24+68)[0] == 2, "Expected Windows GUI PE32+")
    # VS_FIXEDFILEINFO signature, structure version, file version and product version.
    major, minor, patch = map(int, v.split("."))
    high, low = (major << 16) | minor, patch << 16
    require(struct.pack("<6I", 0xfeef04bd, 0x10000, high, low, high, low) in data,
            "Windows file or product version mismatch")
    for text in ("Rewire Agent", "Rewire-Agent.exe", v):
        require((text + "\0").encode("utf-16-le") in data, f"Missing PE metadata: {text}")
    pe = subprocess.check_output(["objdump", "-p", path], text=True, env={**os.environ, "LC_ALL": "C"})
    resources = set(re.findall(r"(?m)^[0-9a-f]+   Entry: ID: 0x([0-9a-f]+)", pe))
    require({3, 14, 16, 24} <= {int(t, 16) for t in resources},
            "Missing icon, group icon, version or manifest")
    require(not re.search(r"DLL Name:\s*(libgcc|libwinpthread|libstdc\+\+)", pe, re.I),
            "This EXE requires a separate MinGW runtime")


def verify_ubuntu(path, v):
    for field, expected in (("Package", "rewire-agent"), ("Version", v), ("Architecture", "amd64")):
        actual = subprocess.check_output(["dpkg-deb", "-f", path, field], text=True).strip()
        require(actual == expected, f"Unexpected DEB {field}: {actual}")
    raw = subprocess.check_output(["dpkg-deb", "--fsys-tarfile", path])
    with tarfile.open(fileobj=io.BytesIO(raw)) as files:
        exe = files.getmember("./usr/bin/rewire-agent")
        require(exe.isfile() and exe.mode & 0o111, "Missing Ubuntu executable")
        data = files.extractfile(exe).read()
        check_elf(data)
        require(v.encode() in data, "Version missing from the Ubuntu executable")
        for member, source in [("./usr/lib/systemd/user/rewire-agent.service", "rewire-agent.service"),
                               ("./usr/share/doc/rewire-agent/README", "README")]:
            require(files.extractfile(member).read() == (HERE / "ubuntu" / source).read_bytes(),
                    f"DEB content mismatch: {member}")


def verify(folder, v):
    exe, deb = names(v)
    for name in (exe, deb, SUMS):
        item = folder / name
        require(item.is_file() and not item.is_symlink(), f"Missing regular file: {item}")
    expected = [f"{sha(folder / name)}  {name}" for name in (exe, deb)]
    actual = (folder / SUMS).read_text(encoding="ascii").splitlines()
    require(sorted(actual) == sorted(expected), "SHA256SUMS does not match this pair")
    verify_windows(folder / exe, v)
    verify_ubuntu(folder / deb, v)


def assets():
    fixed = {
        "rewire.png": CLIENT / "assets/rewire.png",
        "wordmark.svg": DESIGN / "rewire.svg",
        "AGENTS.md": CLIENT / "assets/workspace-agents.md",
        "getting-started.txt": CLIENT / "使用说明.txt",
        "Ubuntu.txt": HERE / "ubuntu/README",
    }
    for shot in (*PAGE.glob("header-*.png"), *PAGE.glob("host-*.png"), *PAGE.glob("mcp-*.png")):
        fixed[shot.name] = shot
    return fixed


def page(folder, v):
    exe, deb = (folder / name for name in names(v))
    fields = {
        "VERSION": v, "EXE": exe.name, "DEB": deb.name,
        "EXE_SHA": sha(exe), "DEB_SHA": sha(deb),
        "EXE_SIZE": f"{exe.stat().st_size / 1048576:.1f} MiB",
        "DEB_SIZE": f"{deb.stat().st_size / 1024:.1f} KiB",
        "CSS": (DESIGN / "rewire.css").read_text(encoding="utf-8").strip(),
        "ICON": (DESIGN / "download.svg").read_text(encoding="utf-8").strip(),
    }
    template = (PAGE / "index.html.in").read_text(encoding="utf-8")
    return re.sub(r"@([A-Z_]+)@", lambda m: fields[m[1]], template)


def check(folder, v):
    verify(folder, v)
    for filename, source in assets().items():
        target = folder / filename
        require(not target.is_symlink() and sha(target) == sha(source), f"Check {target}")
    html = (folder / "index.html").read_text(encoding="utf-8")
    require(html == page(folder, v), "Download page differs from the release inputs")
    for ref in re.findall(r'(?:href|src|download)="([^"]+)"', html):
        require(Path(ref).name == ref and (folder / ref).is_file(), f"Broken link: {ref}")


def archive(source, dest, v):
    require(not dest.exists() and not dest.is_symlink(), f"Release already exists: {dest}")
    verify(source, v)
    dest.parent.mkdir(parents=True, exist_ok=True)
    # Assemble out of sight and verify the copy before a same-filesystem rename.
    with tempfile.TemporaryDirectory(prefix=".archive-", dir=dest.parent) as staging:
        bundle = Path(staging) / v
        bundle.mkdir()
        for filename in (*names(v), SUMS):
            shutil.copyfile(source / filename, bundle / filename)
        for filename, path in assets().items():
            shutil.copyfile(path, bundle / filename)
        (bundle / "index.html").write_text(page(bundle, v), encoding="utf-8")
        check(bundle, v)
        subprocess.run(["mv", "-nT", "--", bundle, dest], check=True)
        require(not bundle.exists(), f"Release already exists: {dest}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("version", "check", "verify", "archive"))
    parser.add_argument("folder", nargs="?", type=Path)
    args = parser.parse_args()
    if (args.action in {"verify", "archive"}) != (args.folder is not None):
        parser.error("verify and archive each take one input folder")
    v = version()
    dest = ROOT / "releases" / v
    if args.action == "version":
        print(v)
    elif args.action == "check":
        check(dest, v)
        print(f"Verified release {dest}")
    elif args.action == "verify":
        verify(args.folder, v)
        print(f"Verified Windows and Ubuntu packages for {v}")
    else:
        archive(args.folder.resolve(), dest, v)
        print(f"Archived {dest}")


if __name__ == "__main__":
    os.umask(0o077)
    try:
        main()
    except (ValueError, OSError, KeyError, struct.error, subprocess.CalledProcessError, tarfile.TarError) as exc:
        raise SystemExit(f"Packaging failed: {exc}") from exc

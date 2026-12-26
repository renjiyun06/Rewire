"""Fetch the pinned Rune source and Ubuntu MinGW packages into a private build cache."""
from concurrent.futures import ThreadPoolExecutor
import hashlib
from pathlib import Path
import subprocess
import sys
import tempfile


HERE = Path(__file__).resolve().parent
LOCK = HERE / "mingw-noble-amd64.sha256"
MIRRORS = ("archive.ubuntu.com", "mirrors.tuna.tsinghua.edu.cn", "mirrors.aliyun.com")
RUNE = "6df64091da05baec40e37acff4fcc251d8a0d827"
RUNE_SHA = "9cd4693dcdccb1897ef593e089b26c9c274f8dd744d6cd70e5116a256a852589"


def sha(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def fetch(path, digest, urls):
    if path.is_file() and sha(path) == digest:
        return
    print(f"Fetching {path.name}", flush=True)
    with tempfile.TemporaryDirectory(dir=path.parent) as temp:
        part = Path(temp) / "download"
        for url in urls:
            cmd = ["curl", "-fsSL", "--proto", "=https", "--proto-redir", "=https",
                   "--retry", "2", "--connect-timeout", "12", "--max-time", "300",
                   "-o", str(part), url]
            if subprocess.run(cmd).returncode == 0 and sha(part) == digest:
                part.replace(path)
                return
    raise SystemExit(f"Download or SHA-256 verification failed for {path.name}")


def prepare(cache):
    downloads = cache / "downloads"
    downloads.mkdir(parents=True, exist_ok=True)
    packages = []
    mingw = cache / ("mingw-" + sha(LOCK)[:16])
    gcc = Path("usr/bin/x86_64-w64-mingw32-gcc")
    with ThreadPoolExecutor(max_workers=4) as pool:
        jobs = [pool.submit(fetch, downloads / "rune.tar.gz", RUNE_SHA,
                            [f"https://codeload.github.com/anomalyco/rune/tar.gz/{RUNE}"])]
        for line in LOCK.read_text(encoding="ascii").splitlines():
            checksum, pool_path = line.split()
            path = downloads / Path(pool_path).name
            packages.append(path)
            urls = [f"https://{mirror}/ubuntu/{pool_path}" for mirror in MIRRORS]
            jobs.append(pool.submit(fetch, path, checksum, urls))
        for job in jobs:
            job.result()
    if not mingw.exists():
        # Unpack only. Neither install packages nor change the host's toolchain.
        with tempfile.TemporaryDirectory(dir=cache) as work:
            tree = Path(work) / "root"
            tree.mkdir()
            for package in packages:
                subprocess.run(["dpkg-deb", "-x", package, tree], check=True)
            (tree / gcc).symlink_to("x86_64-w64-mingw32-gcc-posix")
            subprocess.run([tree / gcc, "-dumpmachine"], check=True)
            tree.rename(mingw)
    for tool in [gcc, gcc.with_name("x86_64-w64-mingw32-windres")]:
        if not (mingw / tool).is_file():
            raise SystemExit(f"Incomplete toolchain in {mingw}")
    print(f"MinGW ready in {mingw.name}")


if __name__ == "__main__":
    prepare(Path(sys.argv[1]).resolve())

"""Provision local Rewire Web users. Only the first explicit 'owner' owns this installation."""
import argparse
import ctypes as ct
import fcntl
import getpass
import json
import os
from pathlib import Path
import sys
import tempfile


def encode(password):
    lib = ct.CDLL("libsodium.so.23")
    if lib.sodium_init() < 0:
        raise RuntimeError("libsodium initialization failed")
    result = ct.create_string_buffer(lib.crypto_pwhash_strbytes())
    lib.crypto_pwhash_str.argtypes = [ct.c_char_p, ct.c_char_p, ct.c_ulonglong,
                                       ct.c_ulonglong, ct.c_size_t]
    if lib.crypto_pwhash_str(result, password, len(password),
                             lib.crypto_pwhash_opslimit_interactive(),
                             lib.crypto_pwhash_memlimit_interactive()) != 0:
        raise RuntimeError("Password hashing failed")
    value = result.value.decode("ascii")
    if not value.startswith("$argon2id$"):
        raise RuntimeError("Argon2id unavailable")
    return value


def provision(folder, operation, name, password):
    if not 1 <= len(name) <= 48 or not all(c.isalnum() or c in '._-' for c in name):
        raise ValueError("Invalid username")
    if not 1 <= len(password) <= 512 or b'\0' in password:
        raise ValueError("Expected 1-512 UTF-8 bytes")
    password.decode('utf-8')
    folder.mkdir(mode=0o700, exist_ok=True, parents=True)
    if folder.is_symlink() or folder.stat().st_mode & 0o077 or folder.stat().st_uid != os.getuid():
        raise ValueError("Web user directory must be private")
    file = folder / "users.json"
    with (folder / ".lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        if operation == 'owner':
            if file.exists():
                raise ValueError("An owner is already configured")
            data = {"owner": name, "users": {}}
        else:
            data = json.loads(file.read_text(encoding="utf-8"))
            if (name in data["users"]) != (operation == 'passwd'):
                raise ValueError("Use add for a new user or passwd for an existing user")
        data["users"][name] = encode(password)
        with tempfile.NamedTemporaryFile(mode="w", dir=folder, delete=False, encoding="utf-8") as out:
            json.dump(data, out, ensure_ascii=False)
            out.flush()
            os.fsync(out.fileno())
        os.replace(out.name, file)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("operation", choices=["owner", "add", "passwd"])
    parser.add_argument("name")
    parser.add_argument("--stdin", action="store_true", help="Read one line from standard input")
    parser.add_argument("--directory", type=Path, default=Path(__file__).resolve().parents[1] / "workbench" / "web")
    args = parser.parse_args()
    if args.stdin:
        secret = sys.stdin.buffer.readline(514).rstrip(b"\r\n")
    else:
        secret = getpass.getpass("Password: ").encode()
        if secret != getpass.getpass("Repeat: ").encode():
            parser.error("Passwords differ")
    provision(args.directory, args.operation, args.name, secret)

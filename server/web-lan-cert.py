"""Issue a local Rewire HTTPS credential. Never installs trust or exports a signing key."""
from datetime import datetime, timedelta, timezone
from ipaddress import ip_address, ip_network
from pathlib import Path
import os
import secrets
import sys

from cryptography import x509
from cryptography.hazmat.primitives import hashes, serialization as enc
from cryptography.hazmat.primitives.asymmetric import rsa
from cryptography.x509.oid import ExtendedKeyUsageOID, NameOID


def issue(folder, host):
    ip = ip_address(host)
    if ip.version != 4 or not ip.is_private:
        raise ValueError("Expected a private IPv4 address")
    os.umask(0o077)
    folder.mkdir(mode=0o700, exist_ok=False)
    now = datetime.now(timezone.utc)
    issuer = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, f"Rewire LAN {host}")])
    ca = rsa.generate_private_key(public_exponent=65537, key_size=3072)
    key = rsa.generate_private_key(public_exponent=65537, key_size=2048)

    def builder(name, public, days):
        return (x509.CertificateBuilder().subject_name(name).issuer_name(issuer)
                .serial_number(x509.random_serial_number()).public_key(public)
                .not_valid_before(now - timedelta(minutes=10)).not_valid_after(now + timedelta(days=days))
                .add_extension(x509.SubjectKeyIdentifier.from_public_key(public), critical=False)
                .add_extension(x509.AuthorityKeyIdentifier.from_issuer_public_key(ca.public_key()), critical=False))

    root = (builder(issuer, ca.public_key(), 366)
            .add_extension(x509.BasicConstraints(ca=True, path_length=0), critical=True)
            .add_extension(x509.KeyUsage(False, False, False, False, False, True, True, False, False), critical=True)
            .add_extension(x509.NameConstraints([x509.IPAddress(ip_network(host + "/32"))],
                                               [x509.DNSName(".")]), critical=True)
            .sign(ca, hashes.SHA256()))
    subject = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, host)])
    server = (builder(subject, key.public_key(), 365)
              .add_extension(x509.BasicConstraints(ca=False, path_length=None), critical=True)
              .add_extension(x509.SubjectAlternativeName([x509.IPAddress(ip)]), critical=False)
              .add_extension(x509.KeyUsage(True, False, True, False, False, False, False, False, False), critical=True)
              .add_extension(x509.ExtendedKeyUsage([ExtendedKeyUsageOID.SERVER_AUTH]), critical=False)
              .sign(ca, hashes.SHA256()))
    del ca
    (folder / "relay.key").write_bytes(secrets.token_hex(32).encode("ascii"))
    (folder / "rewire-ca.cer").write_bytes(root.public_bytes(enc.Encoding.DER))
    (folder / "rewire-ca.pem").write_bytes(root.public_bytes(enc.Encoding.PEM))
    (folder / "server.pem").write_bytes(server.public_bytes(enc.Encoding.PEM) +
        key.private_bytes(enc.Encoding.PEM, enc.PrivateFormat.TraditionalOpenSSL, enc.NoEncryption()))
    print("Rewire public CA SHA-256", root.fingerprint(hashes.SHA256()).hex())


if __name__ == "__main__":
    issue(Path(sys.argv[1]), sys.argv[2])

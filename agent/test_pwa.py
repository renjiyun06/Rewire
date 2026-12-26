"""Check the LAN chat deployment with a verified CA. No real message or command is submitted."""
from hashlib import sha256
from http.client import HTTPConnection, HTTPSConnection
import json
from pathlib import Path
import ssl
from struct import unpack
import sys
import unittest

HERE = Path(__file__).resolve().parent
SERVER = HERE.parent / "server"
LAN = json.loads((HERE / "lan.json").read_text("utf-8-sig"))
HOST, PORT = LAN["host"], LAN["port"]
ORIGIN = f"https://{HOST}:{PORT + 1}"
NODE = {"X-Rewire": "node-sessions"}


class ChatPwaTests(unittest.TestCase):
    expected_scope = None

    def request(self, path, method="GET", status=200, tls=True, **headers):
        if tls:
            conn = HTTPSConnection(HOST, PORT + 1, context=self.context, timeout=20)
        else:
            conn = HTTPConnection(HOST, PORT, timeout=20)
        try:
            body = None
            if method == "POST":
                body = b"[]"  # Invalid packet with no target, operation or message.
                headers["Content-Type"] = "application/json"
            conn.request(method, path, body, headers)
            r = conn.getresponse()
            self.assertEqual(r.status, status, f"{method} {path}")
            self.assertIsNone(r.getheader("Access-Control-Allow-Origin"))
            return r.headers, r.read()
        finally:
            conn.close()

    def test_chat(self):
        hdr, page = self.request("/")
        self.assertEqual(hdr["Cache-Control"], "no-store")
        self.assertIn("worker-src 'self'", hdr["Content-Security-Policy"])
        self.assertIn("manifest-src 'self'", hdr["Content-Security-Policy"])
        self.assertEqual(page, self.request("/", tls=False)[1])
        text = page.decode()
        for marker in ('id="session"', 'id="install"', 'href="/manifest.webmanifest"',
                       'register("/sw.js"', f'href="{ORIGIN}/"', '此设备仅可查看'):
            self.assertIn(marker, text)
        for old in ("平台动态", "接入指南", "术语表", "本机代理未接入", "本机代理未连接", "/agent/status"):
            self.assertNotIn(old, text)

    def test_assets(self):
        sizes = {"rewire-180.png": 180, "rewire-192.png": 192, "rewire-512.png": 512,
                 "rewire-maskable-512.png": 512}
        types = {"manifest.webmanifest": "application/manifest+json", "sw.js": "text/javascript",
                 "42c-flow.png": "image/png",
                 **{name: "image/png" for name in sizes}}
        for name, mime in types.items():
            with self.subTest(asset=name):
                path = "/" + name
                hdr, data = self.request(path, Origin=ORIGIN)
                self.assertEqual(hdr.get_content_type(), mime)
                self.assertEqual(hdr["Cache-Control"], "no-cache")
                head, empty = self.request(path, "HEAD")
                self.assertEqual(int(head["Content-Length"]), len(data))
                self.assertEqual(empty, b"")
                directory = HERE.parent / "design/generated" if name == "42c-flow.png" else SERVER
                self.assertEqual(sha256(data).digest(), sha256((directory / name).read_bytes()).digest())
                if name == "42c-flow.png":
                    self.assertEqual(unpack(">II", data[16:24]), (128, 44 * 128))
                if name in sizes:
                    self.assertEqual(unpack(">II", data[16:24]), (sizes[name],) * 2)
                elif name == "manifest.webmanifest":
                    manifest = json.loads(data)
                    self.assertEqual(manifest["display"], "standalone")
                    for key in ("start_url", "id", "scope"):
                        self.assertEqual(manifest[key], "/")
                    self.assertEqual({i["src"] for i in manifest["icons"]},
                                     {"/" + n for n in sizes if sizes[n] != 180})

    def test_public_ca(self):
        for tls in (False, True):
            hdr, data = self.request("/rewire-ca.cer", tls=tls)
            self.assertEqual(hdr.get_content_type(), "application/x-x509-ca-cert")
            self.assertEqual(data, self.context.get_ca_certs(binary_form=True)[0])

    def test_session_permissions(self):
        path = "/node/sessions"
        hdr, data = self.request(path, **NODE)
        self.assertIsInstance(json.loads(data)["groups"], list)
        access = hdr["X-Rewire-Access"]
        self.assertIn(access, ("read", "write"))
        scope = hdr["X-Rewire-Chat-Scope"]
        self.assertIn(scope, ("devices", "lan"))
        if scope == "lan":
            self.assertEqual(access, "write")
        plain = self.request(path, tls=False, **NODE)[0]
        for name in ("X-Rewire-Access", "X-Rewire-Chat-Scope", "Cache-Control"):
            self.assertEqual(hdr[name], plain[name])
        self.assertEqual(hdr["Cache-Control"], "no-store")
        if self.expected_scope:
            self.assertEqual(scope, self.expected_scope)
        self.request(path, "POST", 400 if access == "write" else 403, Origin=ORIGIN, **NODE)
        self.request(path, "POST", 403, **NODE)
        self.request(path, "POST", 403, Origin="https://example.invalid", **NODE)
        self.request(path, status=403, **NODE, **{"Sec-Fetch-Site": "cross-site"})
        self.request(path, status=403, Host="example.invalid", **NODE)
        self.request(path, status=403)

    def test_web_only(self):
        for path in ("/mcp", "/health", "/agent", "/agent/status", "/node/main", "/server.pem", "/relay.key",
                     "/tls/server.pem", "/tls/relay.key", "/tls/rewire-ca.pem", "/tls/rewire-ca.cer",
                     "/nginx.conf", "/private/bridge.conf", "/logs/error.log"):
            self.request(path, status=404)

    def test_proxy_peer(self):
        # Read the directory only. Forwarding headers must not change the peer.
        path = "/node/sessions"
        headers, body = self.request(path, **NODE)
        forwarded, data = self.request(path, **NODE, **{
            "Forwarded": "for=192.0.2.31", "X-Forwarded-For": "192.0.2.31",
            "X-Real-IP": "192.0.2.31", "X-Zinc-Remote-Address": "192.0.2.31",
            "X-Rewire-Bridge": "invalid",
        })
        self.assertIsNone(forwarded.get("X-Rewire-Bridge"))
        self.assertEqual(forwarded["X-Rewire-Access"], headers["X-Rewire-Access"])
        self.assertEqual(forwarded["X-Rewire-Chat-Scope"], headers["X-Rewire-Chat-Scope"])
        def local_flags(raw):
            return [g["local"] for g in json.loads(raw)["groups"]]
        self.assertEqual(local_flags(data), local_flags(body))
        self.assertEqual(local_flags(data), local_flags(self.request(path, tls=False, **NODE)[1]))

    def test_download(self):
        version = LAN["download"]["version"]
        self.assertRegex(version, r"^\d+\.\d+\.\d+$")
        name = f"Rewire-Agent-v{version}-Windows-x64.exe"
        _, data = self.request("/downloads/" + name)
        published = HERE.parent / "releases" / version / name
        self.assertEqual(sha256(data).hexdigest(), LAN["download"]["sha256"])
        if published.is_file():
            self.assertEqual(sha256(data).digest(), sha256(published.read_bytes()).digest())


if __name__ == "__main__":
    if len(sys.argv) < 2:
        raise SystemExit("Pass the verified rewire-ca.pem path as the first argument.")
    ChatPwaTests.context = ssl.create_default_context(cafile=sys.argv.pop(1))
    if len(sys.argv) > 1 and sys.argv[1] in ("devices", "lan"):
        ChatPwaTests.expected_scope = sys.argv.pop(1)
    unittest.main()

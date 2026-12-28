"""Check direct HTTP access from a LAN client. No local agent is needed."""
from concurrent.futures import ThreadPoolExecutor
import hashlib
import http.client
import json
import re
from pathlib import Path
import unittest

CONFIG = json.loads(Path(__file__).with_name("lan.json").read_text("utf-8-sig"))
LIST = {"jsonrpc": "2.0", "id": 1, "method": "tools/list"}


class LanTests(unittest.TestCase):
    def request(self, method, path, packet=None, status=200, **headers):
        conn = http.client.HTTPConnection(CONFIG["host"], CONFIG["port"], timeout=8)
        try:
            body = None if packet is None else json.dumps(packet)
            if body is not None:
                headers["Content-Type"] = "application/json"
            conn.request(method, path, body, headers)
            response = conn.getresponse()
            self.assertEqual(response.status, status)
            self.assertIsNone(response.getheader("WWW-Authenticate"))
            if status in (202, 403, 404, 405):
                self.assertEqual(response.length, 0)
            body = response.read()
            return json.loads(body) if body else None
        finally:
            conn.close()

    def post(self, path, packet, status=200, **headers):
        return self.request("POST", path, packet, status, **headers)

    def test_object_protocol_requires_compatible_agent(self):
        # The registration is rejected before any node, agent, or message is created.
        msg = {"op": "hello", "version": "0.4.3", "machine": "f"*64,
               "instance": "f"*32, "agent": "LegacyProtocolProbe", "ready": False}
        self.assertEqual(self.post("/agent", msg, status=409)["reason"], "upgrade-required")
        stale = self.post("/agent", {"op": "done", "agent": "LegacyProtocolProbe",
                                    "instance": "f"*32, "id": "not-a-call",
                                    "text": "not-a-result", "lease": "stale"})
        self.assertFalse(stale["ok"])

    def test_image_homepage(self):
        conn = http.client.HTTPConnection(CONFIG["host"], CONFIG["port"], timeout=8)
        try:
            conn.request("GET", "/")
            response = conn.getresponse()
            self.assertEqual(response.status, 200)
            self.assertEqual(response.headers.get_content_type(), "text/html")
            self.assertEqual(response.headers.get_content_charset(), "utf-8")
            self.assertEqual(response.getheader("Cache-Control"), "no-store")
            body = response.read().decode("utf-8")
            # Compare the served image to the same source files as the desktop preview.
            root = Path(__file__).resolve().parents[1]
            generated = root / "design" / "generated"
            tokens = (generated / "rewire.css").read_text("utf-8").rstrip()
            logo = (generated / "rewire.svg").read_text("utf-8").rstrip().replace(
                "<svg ", '<svg class="wordmark" aria-hidden="true" ', 1)
            normalized = body.replace("\r\n", "\n").replace("\r", "\n")
            self.assertEqual(normalized.count(tokens), 1, "Check generated web tokens")
            self.assertEqual(normalized.count(logo), 1, "Check generated Rewire wordmark")
            names = set(re.findall(r"(--rw-[\w-]+)\s*:", tokens))
            # Compare the bundled scripts (including host and phone controls) and styles
            # to the checked-in Pharo methods. Raw JS still contains build placeholders.
            home = (root / "server/tonel/Rewire-Home/RwHomePage.class.st").read_text("utf-8")
            for asset in ("styles", "chatStyles", "script", "chatScript"):
                start = f"RwHomePage class >> {asset} [\n    ^ '"
                source = home.split(start, 1)[1].split("'\n]\n\n{ #category", 1)[0].replace("''", "'")
                self.assertEqual(normalized.count(source), 1, f"Check deployed {asset}")
                if asset in ("styles", "chatStyles"):
                    source = source.removeprefix(tokens)
                    refs = set(re.findall(r"var\((--rw-[\w-]+)", source))
                    self.assertTrue(refs, asset)
                    self.assertFalse(refs - names, f"Unknown tokens in {asset}: {refs - names}")
                    with self.subTest(css=asset):
                        self.assertNotRegex(source, r"(?i)#[0-9a-f]{3,8}(?![\w-])|(?:rgb|hsl)a?\(")
            self.assertNotIn("--blue:", body)
            self.assertNotIn("@WORDMARK@", body)
            for menu in ("session-tools", "view-tools", "help-tools", "menu-context"):
                self.assertNotIn(f'id="{menu}"', body)
            self.assertIn('id="new-context"', body)
            self.assertIn('id="rw-tip"', body)
            self.assertIn('aria-keyshortcuts="Enter"', body)
            self.assertIn("此设备仅可查看会话", body)
            self.assertIn('rel="manifest" href="/manifest.webmanifest"', body)
            self.assertIn('rel="apple-touch-icon"', body)
            self.assertIn('id="install"', body)
            self.assertIn('id="picker-open"', body)
            self.assertIn('id="session-list"', body)
            self.assertIn("X-Rewire-Session", body)
            self.assertIn("/node/sessions", body)
            self.assertIn("下载代理", body)
            self.assertEqual(body.count('id="session"'), 1)
            for old in ("平台动态", "接入指南", "术语表", "返回首页", "本机代理未连接",
                        "本机代理未接入", "/agent/status", "/home/", "@FILE@", "@SECURE@", "@CHAT@"):
                self.assertNotIn(old, body)
            csp = response.getheader("Content-Security-Policy")
            for src in ("worker-src 'self'", "manifest-src 'self'", "connect-src 'self'"):
                self.assertIn(src, csp)
        finally:
            conn.close()
        self.post("/", {}, 405)
        self.request("GET", "/", status=403, Host="example.invalid")
        self.request("GET", "/", status=403, Origin="https://example.invalid")

    def test_http_health(self):
        self.assertEqual(self.request("GET", "/health"), {"service": "Rewire", "status": "ok"})
        self.request("GET", "/absent", status=404)
        self.post("/health", {}, 405)
        for path in ("/agent", "/mcp"):
            self.request("GET", path, status=405)

    def test_download(self):
        # The image can still serve an earlier build after local packaging.
        version = CONFIG["download"]["version"]
        self.assertRegex(version, r"^\d+\.\d+\.\d+$")
        name = f"Rewire-Agent-v{version}-Windows-x64.exe"
        path = f"/downloads/{name}"
        conn = http.client.HTTPConnection(CONFIG["host"], CONFIG["port"], timeout=30)
        try:
            conn.request("GET", "/")
            homepage = conn.getresponse()
            home = homepage.read().decode("utf-8")
            if homepage.status == 302:
                # A login-enabled image sends HTTP browsers to the HTTPS login.
                location = f"https://{CONFIG['host']}:47664/"
                self.assertEqual(homepage.getheader("Location"), location)
                self.assertEqual(home.strip(), f"Redirect {location}")
            else:
                self.assertEqual(homepage.status, 200)
                self.assertEqual(home.count(f'href="{path}"'), 1)
                self.assertEqual(home.count(f'download="{name}"'), 1)
                self.assertNotIn("Rewire-Agent-Windows-x64.zip", home)
            for method in ("HEAD", "GET"):
                conn.request(method, path)
                response = conn.getresponse()
                self.assertEqual(response.status, 200)
                self.assertEqual(response.getheader("Content-Type"), "application/octet-stream")
                self.assertEqual(response.getheader("Content-Disposition"), f'attachment; filename="{name}"')
                self.assertEqual(response.getheader("X-Content-Type-Options"), "nosniff")
                self.assertEqual(response.getheader("Cache-Control"), "no-store")
                data = response.read()
                if method == "HEAD":
                    self.assertEqual(data, b"")
                    size = int(response.getheader("Content-Length"))
                else:
                    self.assertEqual(len(data), size)
                    self.assertEqual(len(data), int(response.getheader("Content-Length")))
            self.assertEqual(data[:2], b"MZ")
            for forbidden in ("Smalltalk imagePath", "/workbench/Rewire.image"):
                for encoding in ("utf-8", "utf-16-le"):
                    self.assertNotIn(forbidden.encode(encoding), data, forbidden)
            offset = int.from_bytes(data[60:64], "little")
            self.assertEqual(data[offset:offset + 4], b"PE\0\0")
            digest = hashlib.sha256(data).hexdigest()
            if homepage.status == 200:
                self.assertIn(digest, home)
            self.assertEqual(digest, CONFIG["download"]["sha256"])
            release = Path(__file__).resolve().parents[1] / "releases" / version / name
            if release.is_file():
                self.assertEqual(digest, hashlib.sha256(release.read_bytes()).hexdigest())
        finally:
            conn.close()
        self.request("GET", "/downloads/absent.exe", status=404)
        self.post(path, {}, 405)
        self.request("GET", path, status=403, Host="example.invalid")
        self.request("GET", path, status=403, Origin="https://example.invalid")

    def test_retired_archive_unavailable(self):
        path = "/downloads/Rewire-Agent-Windows-x64.zip"
        self.request("GET", path, status=404)
        self.request("GET", "/downloads/absent.zip", status=404)
        self.post(path, {}, 404)
        self.request("GET", path, status=403, Host="example.invalid")

    def test_zinc_uses_actual_socket_peer(self):
        fake = {"X-Zinc-Remote-Address": "192.0.2.11", "X-Forwarded-For": "192.0.2.11"}
        self.assertEqual(self.request("GET", "/health", **fake)["status"], "ok")

    def test_concurrent_clients(self):
        def read(i):
            if i % 2:
                return self.request("GET", "/health")["service"] == "Rewire"
            return self.post("/mcp", LIST)["result"]["tools"][0]["name"] == "rewire_eval"
        with ThreadPoolExecutor(max_workers=4) as clients:
            self.assertTrue(all(clients.map(read, range(12))))

    def test_initialize_and_notify_without_token(self):
        init = {"jsonrpc": "2.0", "id": 0, "method": "initialize",
                "params": {"protocolVersion": "2025-11-25", "capabilities": {},
                           "clientInfo": {"name": "loopback-test", "version": "1"}}}
        self.assertEqual(self.post("/mcp", init)["result"]["serverInfo"]["name"], "rewire")
        self.assertIsNone(self.post("/mcp", {"jsonrpc": "2.0", "method": "notifications/initialized"}, 202))

    def test_mcp_without_token(self):
        tools = self.post("/mcp", LIST)["result"]["tools"]
        description = next(t["description"] for t in tools if t["name"] == "rewire_eval")
        self.assertNotIn("imagePath", description)
        self.assertNotIn("/home/", description)
        packet = {"jsonrpc": "2.0", "id": 2, "method": "tools/call",
                  "params": {"name": "rewire_eval", "arguments": {"code": "1 + 1"}}}
        result = self.post("/mcp", packet)["result"]
        self.assertFalse(result.get("isError", False))
        self.assertEqual(result["content"][0]["text"], "2")

    def test_agent_without_token_rejects_unassigned_call(self):
        packet = {"agent": CONFIG["agent"], "op": "beat", "id": "missing",
                  "lease": "missing", "instance": "missing"}
        self.assertIs(self.post("/agent", packet)["ok"], False)

    def test_agent_status_for_actual_peer(self):
        local = self.request("GET", "/agent/status")
        self.assertIsInstance(local["connected"], bool)
        self.assertEqual(set(local), {"connected", "agent", "version", "busy", "ready"}
                         if local["connected"] else {"connected"})
        for key in ("X-Zinc-Remote-Address", "X-Forwarded-For"):
            forwarded = self.request("GET", "/agent/status", **{key: "192.168.1.253"})
            self.assertEqual(forwarded.get("agent"), local.get("agent"))
        self.post("/agent/status", {}, 405)
        self.request("GET", "/agent/status", status=403, Host="example.invalid")
        self.request("GET", "/agent/status", status=403, Origin="https://example.invalid")

    def test_main_session_follows_local_agent(self):
        # Never submit a turn. No node selector is supplied by the browser.
        headers = {"X-Rewire": "node-main"}
        view = self.request("GET", "/node/main", **headers)
        local = self.request("GET", "/agent/status")
        self.assertEqual(view["connected"], local["connected"])
        if not view["connected"]:
            self.assertEqual(view, {"connected": False})
            return
        self.assertEqual(view["agent"], local["agent"])
        self.assertIsInstance(view["turns"], list)
        self.assertTrue({"machine", "thread", "lease", "instance"}.isdisjoint(view))
        headers["X-Rewire-Revision"] = view["revision"]
        again = self.request("GET", "/node/main", **headers)
        if again.get("revision") == view["revision"]:
            self.assertNotIn("turns", again)

    def test_desktop_directory_requires_current_registration(self):
        packet = {"op": "browse", "agent": "DesktopDirectoryProbe", "instance": "not-registered"}
        self.assertEqual(self.post("/agent", packet), {"ok": False, "reason": "register"})
        self.post("/agent", packet, 403, Origin="https://example.invalid")

    def test_web_session_directory(self):
        # Discover sessions without fetching remote chat history or submitting a turn.
        path = "/node/sessions"
        headers = {"X-Rewire": "node-sessions"}
        result = self.request("GET", path, **headers)
        self.assertIsNone(result["view"])
        seen = set()
        for group in result["groups"]:
            self.assertEqual(set(group), {"agent", "ready", "local", "sessions"})
            self.assertTrue(group["sessions"][0]["main"])
            for item in group["sessions"]:
                self.assertEqual(set(item), {"id", "name", "main", "pending"})
                self.assertRegex(item["id"], r"^node_[0-9a-f]{56}$")
                self.assertNotIn(item["id"], seen)
                seen.add(item["id"])
        local = [g for g in result["groups"] if g["local"]]
        self.assertLessEqual(len(local), 1)
        if local:
            key = local[0]["sessions"][0]["id"]
            headers["X-Rewire-Session"] = key
            view = self.request("GET", path, **headers)["view"]
            self.assertEqual(view["id"], key)
            self.assertIsInstance(view["turns"], list)
            private = {"machine", "thread", "lease", "instance", "activity", "steps", "progress", "sessionId"}
            self.assertTrue(private.isdisjoint(view))
            for turn in view["turns"]:
                self.assertTrue(private.isdisjoint(turn))
            headers["X-Rewire-Revision"] = view["revision"]
            again = self.request("GET", path, **headers)["view"]
            if again["revision"] == view["revision"]:
                self.assertNotIn("turns", again)

    def test_web_session_selection_guards(self):
        path = "/node/sessions"
        headers = {"X-Rewire": "node-sessions"}
        base = f'http://{CONFIG["host"]}:{CONFIG["port"]}'
        self.request("GET", path, status=403)
        self.request("GET", path, status=403, Host="example.invalid", **headers)
        self.request("GET", path, status=403, **{"X-Rewire": "node-main"})
        self.request("GET", path, status=403, **headers, **{"Sec-Fetch-Site": "cross-site"})
        self.post(path, {}, 403, Origin="https://example.invalid", **headers)
        self.post(path, {}, 403, **headers)
        self.post(path, [], 400, Origin=base, **headers)
        self.assertEqual(self.post(path, {}, 409, Origin=base, **headers)["reason"], "missing")
        headers["X-Rewire-Session"] = "main"
        self.assertEqual(self.request("GET", path, status=400, **headers)["reason"], "invalid-session")
        headers["X-Rewire-Session"] = "node_" + "z"*56
        self.assertIsNone(self.request("GET", path, **headers)["view"])
        self.assertEqual(self.post(path, {}, 409, Origin=base, **headers)["reason"], "missing")

    def test_browser_main_session_origin(self):
        headers = {"X-Rewire": "node-main"}
        base = f'http://{CONFIG["host"]}:{CONFIG["port"]}'
        self.request("GET", "/node/main", status=403)
        self.request("GET", "/node/main", status=403, Host="example.invalid", **headers)
        self.post("/node/main", {}, 403, **headers)
        self.post("/node/main", {}, 403, Origin="https://example.invalid", **headers)
        self.post("/node/main", {}, 403, Origin=base)
        self.post("/node/main", [], 400, Origin=base, **headers)
        for path in ("/agent", "/mcp"):
            self.post(path, {}, 403, Origin=base, **headers)

    def test_identity_and_client_generation_required(self):
        data = {"agent": "Test", "op": "take"}
        self.assertEqual(self.post("/agent", data, status=409)["reason"], "upgrade-required")
        data.update(op="hello", instance="invalid")
        self.assertEqual(self.post("/agent", data)["reason"], "invalid-client")

    def test_only_current_installer_is_served(self):
        for version in ("0.2.0", "0.8.3", "0.9.0", "0.9.7"):
            with self.subTest(version=version):
                path = f"/downloads/Rewire-Agent-v{version}-Windows-x64.exe"
                self.request("GET", path, status=404)

    def test_rejects_browser_origin_and_unexpected_host(self):
        for path in ("/mcp", "/agent", "/health"):
            self.post(path, LIST, 403, Origin="https://example.invalid")
            self.post(path, LIST, 403, Host="example.invalid")


if __name__ == "__main__":
    unittest.main(verbosity=2)

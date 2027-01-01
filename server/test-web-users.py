"""Use the disposable loopback harness. --browser adds HTTPS and real Chromium/WebKit."""
from http.client import HTTPConnection
import base64
import hashlib
import json
import os
from pathlib import Path
import runpy
import secrets
import subprocess
import sys
import time
import uuid

ROOT = Path(__file__).resolve().parents[1]
sandbox = runpy.run_path(str(ROOT / "server/test-remote-activity.py"))
provision = runpy.run_path(str(ROOT / "server/web-users.py"))["provision"]


def run(port):
    host = f"127.0.0.1:{port + 1}"
    origin = "https://" + host
    key = secrets.token_hex(32)

    def request(path, body=None, headers=None, status=200, secure=True, peer=1):
        h = {"Content-Type": "application/json"}
        if secure:
            h.update({"Host": host, "X-Real-IP": "127.0.0.1", "X-Rewire-Bridge": key})
        h.update(headers or {})
        conn = HTTPConnection("127.0.0.1", port + (2 if secure else 0), timeout=10,
                              source_address=(f"127.0.0.{peer}",0))
        try:
            conn.request("GET" if body is None else "POST", path,
                         body if isinstance(body, bytes) else json.dumps(body) if body is not None else None, h)
            res = conn.getresponse()
            raw = res.read()
            assert res.status == status, (path, res.status, status)
            return res.headers, raw
        finally:
            conn.close()

    for _ in range(150):
        try:
            request("/health", secure=False)
            break
        except OSError:
            time.sleep(.05)
    else:
        raise RuntimeError("Loopback VM did not start")

    def evaluate(code):
        reply = json.loads(request("/mcp", dict(jsonrpc="2.0", method="tools/call", id=1,
                           params=dict(name="rewire_eval", arguments=dict(code=code))), secure=False)[1])["result"]
        assert not reply["isError"], reply
        return reply["content"][0]["text"]

    home = Path(evaluate("Smalltalk imageDirectory parent fullName"))
    assert home.name == "sandbox" and home.parent.name.startswith("rewire-activity-")
    (home / "design").symlink_to(ROOT / "design", target_is_directory=True)
    tls = home / "nginx/tls"
    tls.mkdir(parents=True)
    (tls / "relay.key").write_text(key)
    users = home / "workbench/web"
    provision(users, "owner", "demo", b"demo-pass")
    provision(users, "add", "viewer", "访客登录".encode())
    provision(users, "add", "peer", b"peer-pass")
    try:
        provision(users, "owner", "second", b"no")
        assert False
    except ValueError:
        pass
    assert (users / "users.json").stat().st_mode & 0o777 == 0o600
    assert "demo-pass" not in (users / "users.json").read_text()
    assert evaluate("Rewire relay executionPeers: #('127.0.0.1') webChat: 'lan'") == "true"
    agent_id = dict(agent="WebTest", instance=secrets.token_hex(16))
    def agent(op, **kwargs):
        return json.loads(request("/agent", dict(agent_id, op=op, **kwargs), secure=False)[1])
    assert agent("hello", machine=secrets.token_hex(32), ready=True, version="0.24.1",
                 executionVersion=1, sessionControl=1, protocol="object-v1",
                 models=[dict(id="gpt-6.3-astra", efforts=["high"], fast=True)])["ok"]
    sid = agent("browse", create="PrivateRoom")["view"]["id"]
    load = "(Smalltalk compiler evaluate: (Smalltalk imageDirectory parent / 'server' / 'install-web-users.st') contents)"
    assert evaluate(load) == "Web accounts active"
    assert evaluate("RwMcpServer startBrowser") == "true"
    assert agent("browse", id=sid)["view"]["id"] == sid
    assert request("/", secure=False, status=302)[0]["Location"] == origin + "/"
    request("/node/main", status=404, secure=False)
    view = {"X-Rewire": "node-sessions", "X-Rewire-View": "chat-controls-v1",
            "X-Rewire-Session": sid, "Origin": origin}
    request("/node/sessions", headers={"X-Rewire":"node-sessions"}, status=403, secure=False)
    h, page = request("/")
    assert b'id="web-login"' in page and b'id="session-list"' not in page and sid.encode() not in page
    assert h["Cache-Control"] == "no-store"
    request("/node/sessions", headers=view, status=401)
    request("/node/sessions", dict(op="web-media"), view, 401)
    request("/node/sessions", headers={"X-Rewire":"canvas-v1"}, status=403)
    print("PASS direct HTTP closed, private Web data requires login, existing agent still connected", flush=True)
    auth = {"Origin": origin, "X-Rewire": "web-account"}
    def identity(cookie, status=200):
        _, body = request("/", dict(op="identity", name="demo", owner=True), dict(auth, Cookie=cookie), status)
        return json.loads(body) if body else None
    identity("", 401)
    def login(name, pw, code=204, old=None):
        payload = dict(op="login", name=name, password=pw)
        headers = dict(auth, Cookie=old) if old else auth
        h, raw = request("/", payload, headers, code)
        if code != 204:
            assert "Set-Cookie" not in h
            return
        value = h["Set-Cookie"]
        assert all(x in value for x in ["__Host-Rewire=", "Secure", "HttpOnly", "SameSite=Strict", "Path=/"])
        return value.split(";", 1)[0]
    request("/", dict(op="login"), {"X-Rewire": "web-account"}, 403)
    request("/", dict(op="logout"), dict(auth, Origin="https://example.invalid"), 403)
    login("absent", "x", 401)
    login("demo", "x", 401)
    cookie = login("demo", "demo-pass")
    assert identity(cookie) == {"name":"demo", "owner":True}
    # A live interface update must keep the current login and the connected node.
    hot = "(Smalltalk compiler evaluate: (Smalltalk imageDirectory parent / 'server' / 'install-web-chats.st') contents)"
    evaluate("RwWebAccess compile: 'refreshInterfaceFrom: root self error: ''outdated interface'''")
    evaluate("RwHomePage class compile: 'chatLayout ^ ''outdated layout'''")
    changed = evaluate(hot)
    assert "refreshInterfaceFrom:" in changed and "chatLayout" in changed
    assert evaluate(hot + " isEmpty") == "true"
    assert identity(cookie) == {"name":"demo", "owner":True}
    assert agent("browse", id=sid)["view"]["id"] == sid
    print("PASS live chat install and repeat update keep logins and node", flush=True)
    owner_page = request("/", headers={"Cookie":cookie})[1]
    for control in (b'session-list', b'directory-tabs', b'sort-session', b'dm-template'):
        assert b'id="' + control + b'"' in owner_page
    cur = dict(view, Cookie=cookie)
    result = json.loads(request("/node/sessions", headers=cur)[1])
    assert result["view"]["id"] == sid and b"PrivateRoom" in json.dumps(result).encode()
    # The desktop and phone have separate cookies for the same workspace.
    phone = login("demo", "demo-pass")
    def overview(cookie, status=200, **values):
        _, body = request("/", dict(op="overview", account="demo", **values),
                          dict(auth, Cookie=cookie), status)
        return json.loads(body) if body else None

    assert overview(cookie) == {"unread": {}, "confirmed": []}
    overview(cookie, 400, seen="bad")
    overview(cookie, 400, check=[["incomplete"]])
    request("/", dict(op="overview", account="viewer"), dict(auth, Cookie=cookie), 401)
    request("/", dict(op="overview", account="demo"), dict(auth, Cookie=cookie, Origin="https://invalid.example"), 403)
    thread = secrets.token_hex(16)
    ids = []
    for i in range(2):
        nonce = str(uuid.uuid4())
        result = json.loads(request("/node/sessions", headers=cur)[1])
        request("/node/sessions", dict(binding=result["view"]["binding"],request=nonce,text="check"),cur)
        lease = agent("take")
        token = dict(id=lease["call"]["id"],lease=lease["lease"])
        assert agent("started", **token, thread=thread, turn="test")["ok"]
        assert overview(cookie, check=[[sid, nonce], [sid, "other"]])["confirmed"] == [nonce]
        ids.append(token["id"])
        ending = "return: 'secret body'" if i==0 else "failWith: 'example failure'"
        assert evaluate(f"(Rewire call: '{ids[-1]}') {ending}") == "true"
        assert agent("done", **token)["ok"]
    notes = overview(cookie)["unread"][sid]
    assert [n["id"] for n in notes] == ids and [n["failed"] for n in notes] == [False,True]
    assert all(set(item)=={"id","at","failed"} for item in notes)
    assert evaluate(hot + " isEmpty") == "true"
    overview(phone, 204, seen=[ids[1]], ackOnly=True)
    assert overview(cookie)["unread"][sid] == notes[:1]
    assert overview(phone, seen=[ids[1]])["unread"][sid] == notes[:1]
    assert overview(cookie, seen=[ids[0]])["unread"] == {}
    assert overview(phone)["unread"] == {}
    result = json.loads(request("/node/sessions", headers=cur)[1])
    print("PASS desktop/phone visible results, failure, stale receipt, send reconciliation", flush=True)
    request("/node/sessions", dict(op="pause", binding=result["view"]["binding"],
            controlVersion=result["view"]["control"]["version"]), cur)
    assert agent("browse", id=sid)["view"]["control"]["paused"]
    print("PASS owner login, same-origin, node list, pause and desktop sync", flush=True)
    other = login("viewer", "访客登录", old=cookie)
    identity(cookie, 401)
    overview(cookie, 401)
    request("/", dict(op="overview", account="viewer"), dict(auth, Cookie=other), 403)
    assert identity(other) == {"name":"viewer", "owner":False}
    request("/node/sessions", headers=cur, status=401)
    _, page = request("/", headers={"Cookie": other})
    assert b'data-web-user="viewer"' in page and b'id="session-list"' not in page
    for packet in [None, dict(op="web-media"), dict(op="web-activity"), dict(op="web-host"),
                   dict(op="web-send"), dict(op="create-session"), dict(op="resume")]:
        _, body = request("/node/sessions", packet, dict(view, Cookie=other), 403)
        assert body == b""
    assert agent("browse", id=sid)["view"]["control"]["paused"]
    cookie = login("demo", "demo-pass", old=other)
    h, _ = request("/", dict(op="logout"), dict(auth, Cookie=cookie), 204)
    assert "Max-Age=0" in h["Set-Cookie"]
    identity(cookie, 401)
    request("/node/sessions", headers=dict(view, Cookie=cookie), status=401)
    cookie = login("demo", "demo-pass")
    assert evaluate(load) == "Web accounts active"
    request("/node/sessions", headers=dict(view, Cookie=cookie), status=401)
    print("PASS member cannot read or operate nodes, rotation, logout, invalidation", flush=True)
    for _ in range(8):
        login("viewer", "wrong", 401)
    login("viewer", "wrong", 429)
    assert evaluate(load) == "Web accounts active"
    print("PASS rate limiting and repeat installation", flush=True)
    check_chats(request, login, origin, evaluate, load)
    if "--shared-files" in sys.argv:
        runpy.run_path(str(ROOT / "server/test-shared-files.py"))["check"](
            request, login, origin, evaluate, home)
    if binary := os.getenv("REWIRE_PROJECT_NODE"):
        assert agent("leave").get("ok") or agent("browse").get("reason") == "register"
        check_download(home, port, binary, request, login, origin, view, auth)
    if "--browser" in sys.argv or "--shared-browser" in sys.argv or os.getenv("REWIRE_DESKTOP_TEST"):
        # A phone with a single node immediately opens its main session.
        request("/agent", dict(op="hello", agent="Laptop", instance=secrets.token_hex(16),
                          machine=secrets.token_hex(32), ready=True, version="0.24.1",
                          protocol="object-v1"), secure=False, peer=2)
        browser(home, port, key)


def check_download(home, port, binary, request, login, origin, view, auth):
    root = home / "项目文件"
    root.mkdir()
    data = bytes(range(256)) * 4096 + b"\x00\xff"
    name = "会议 资料.xlsx"
    (root / name).write_bytes(data)
    (root / "zero").touch()
    (root / "outside").symlink_to(home)
    header = dict(auth, Cookie=login("demo", "demo-pass"))
    guest = dict(auth, Cookie=login("viewer", "访客登录"))
    node = subprocess.Popen([binary, "projects::tests::project_node", "--ignored", "--exact"],
                            env=dict(os.environ, REWIRE_PROJECT_TEST_PORT=str(port), REWIRE_PROJECT_ROOTS=str(root)))
    try:
        headers = dict(view, Cookie=header["Cookie"])
        headers.pop("X-Rewire-Session")
        for _ in range(100):
            groups = json.loads(request("/node/sessions", headers=headers)[1])["groups"]
            group = next((g for g in groups if g["agent"] == "ProjectNode" and "projectBinding" in g), None)
            if group:
                break
            time.sleep(.05)
        assert group and group["projectDownload"]
        owner, binding = group["sessions"][0]["id"], group["projectBinding"]
        headers["X-Rewire-Session"] = owner
        create = dict(op="project-create", binding=binding, path=str(root), icon="book", name="下载测试")
        project = json.loads(request("/node/sessions", create, headers)[1])["project"]["id"]
        packet = dict(op="project-download", owner=owner, project=project, binding=binding, parts=[name], offset=0)
        request("/", packet, auth, 401)
        request("/", packet, guest, 403)
        request("/", packet, dict(header, Origin="https://invalid.example"), 403)
        def read(status=200, **changes):
            return json.loads(request("/", dict(packet, **changes), header, status)[1])
        for change in [dict(parts=[]), dict(parts=["..", name]), dict(path=str(root)),
                       dict(offset=-1), dict(offset=3), dict(binding="stale"), dict(parts=["outside", name])]:
            assert not read(409, **change)["ok"]
        assert read(parts=["zero"])["page"]["data"] == ""
        pages = [read(offset=i)["page"] for i in range(3)]
        assert len({p["version"] for p in pages}) == 1
        blocks = [base64.b64decode(p["data"], validate=True) for p in pages]
        for i, (block, page) in enumerate(zip(blocks, pages)):
            assert page["size"] == len(data) and page["offset"] == i
            assert hashlib.sha256(block).hexdigest() == page["digest"]
        assert b"".join(blocks) == data
        (root / name).write_bytes(data[::-1])
        assert read()["page"]["version"] != pages[0]["version"]
        (home / "test-download.json").write_text(json.dumps(packet))
        print("PASS authenticated original download, binary blocks, empty files, changes, scope and denied paths", flush=True)
        if os.getenv("REWIRE_DESKTOP_TEST"):
            browser(home, port, (home / "nginx/tls/relay.key").read_text(), download=True)
    finally:
        node.terminate()
        node.wait(timeout=5)


def check_chats(request, login, origin, evaluate, load):
    # Two ordinary accounts can exchange messages without the owner's participation.
    cookies = {name: login(name, password) for name, password in
               [("demo", "demo-pass"), ("viewer", "访客登录"), ("peer", "peer-pass")]}

    def chat(who, op="list", status=200, **kw):
        opts = {"Origin": origin, "X-Rewire": "web-chats", "Cookie": cookies[who]}
        _, body = request("/", dict(account=who, op=op, **kw), opts, status)
        return json.loads(body) if body else None

    headers = {"X-Rewire": "web-chats", "Origin": origin}
    request("/", dict(op="list"), headers, 401)
    headers["Cookie"] = cookies["viewer"]
    request("/", dict(op="list", account="demo"), headers, 401)
    request("/", dict(op="list", account="viewer"), dict(headers, Origin="https://example.invalid"), 403)
    request("/", dict(op="list", account="viewer"), dict(headers, **{"Sec-Fetch-Site":"cross-site"}), 403)
    assert chat("viewer")["contacts"] == ["demo", "peer"]
    chat("viewer", "create", 400, peer="viewer", request=str(uuid.uuid4()))
    chat("viewer", "create", 400, peer="peer", subject="a"*65, request=str(uuid.uuid4()))
    spec = dict(peer="peer", subject="报价确认", request=str(uuid.uuid4()))
    target = chat("viewer", "create", **spec)["id"]
    assert chat("viewer", "create", **spec)["id"] == target
    assert chat("peer", "create", peer="viewer", request=str(uuid.uuid4()))["id"] != target
    msg = dict(id=target, text="你好\n<hello> 🎁", author="demo", request=str(uuid.uuid4()))
    chat("viewer", "send", **msg)
    chat("viewer", "send", **msg)
    chat("viewer", "send", 409, **dict(msg, text="changed"))
    chat("viewer", "send", 400, id=target, text=" ", request=str(uuid.uuid4()))
    assert not chat("demo")["threads"]
    for op in ("send", "read", "history"):
        chat("demo", op, 404, **msg)
    assert chat("peer")["threads"][0]["unread"] == 1
    assert chat("viewer")["threads"][0]["unread"] == 0
    assert evaluate("Rewire relay executionPeers: #('127.0.0.1') webChat: 'devices'") == "true"
    outside = dict(headers, **{"X-Real-IP": "127.0.0.2"})
    assert not json.loads(request("/", dict(op="list", account="viewer"), outside)[1])["writable"]
    request("/", dict(op="create", account="viewer", **spec), outside, 403)
    request("/", dict(op="send", account="viewer", **msg), outside, 403)
    assert evaluate("Rewire relay executionPeers: #('127.0.0.1') webChat: 'lan'") == "true"
    chat("peer", "read", 400, id=target, through=2)
    chat("peer", "read", 204, id=target, through=1)
    chat("peer", "read", 204, id=target, through=0)
    state = chat("peer")
    assert state["threads"][0]["unread"] == 0
    chat("peer", revision=state["revision"], status=204)
    # Reload from the private journal in the disposable image.
    evaluate("RwWebAccess removeProperty: #chats. true")
    assert evaluate(load) == "Web accounts active"
    chat("peer", status=401)
    cookies["peer"] = login("peer", "peer-pass")
    assert chat("peer")["threads"][0]["unread"] == 0
    history = chat("peer", "history", id=target)
    assert history["count"] == 1 and history["messages"][0]["author"] == "viewer"
    assert history["messages"][0]["text"] == msg["text"]
    for i in range(51):
        chat("peer", "send", id=target, text=str(i), request=str(uuid.uuid4()))
    assert chat("peer", "history", id=target)["messages"][0]["number"] == 3
    assert len(chat("peer", "history", id=target, before=3)["messages"]) == 2
    assert len(chat("peer", "history", id=target, after=51)["messages"]) == 1
    print("PASS private user chats, scope, multiple topics, retries, unread, journal, pagination", flush=True)


def browser(home, port, key, download=False):
    nginx = ROOT / "nginx/sbin/nginx"
    work = home / "nginx"
    (work / "logs").mkdir(exist_ok=True)
    subprocess.run(["openssl", "req", "-x509", "-newkey", "rsa:2048", "-nodes",
                    "-subj", "/CN=localhost", "-addext", "subjectAltName=IP:127.0.0.1",
                    "-addext", "basicConstraints=critical,CA:FALSE", "-days", "1", "-keyout", "server.key",
                    "-out", "server.crt"], cwd=work, check=True, stderr=subprocess.DEVNULL)
    (work / "nginx.conf").write_text(f"""
daemon off;
pid nginx.pid;
error_log logs/error.log warn;
events {{}}
http {{
    access_log off;
    client_body_temp_path body;
    proxy_temp_path proxy;
    fastcgi_temp_path fastcgi;
    uwsgi_temp_path uwsgi;
    scgi_temp_path scgi;
    server {{
        listen 127.0.0.1:{port+1} ssl;
        ssl_certificate server.crt;
        ssl_certificate_key server.key;
        location / {{
            proxy_set_header Host $http_host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Rewire-Bridge {key};
            proxy_pass http://127.0.0.1:{port+2};
        }}
    }}
}}
""")
    proxy = subprocess.Popen([nginx, "-p", str(work)+"/", "-c", "nginx.conf"], cwd=work)
    try:
        if exe := os.getenv("REWIRE_DESKTOP_TEST"):
            test = "account::download::tests::loopback_download" if download else "account::tests::loopback_identity"
            subprocess.run([exe, "--ignored", "--exact", test],
                           env={**os.environ, "REWIRE_TEST_PORT": str(port+1),
                                "REWIRE_DOWNLOAD_PACKET": (home / "test-download.json").read_text() if download else "",
                                "REWIRE_TEST_CA": (work/"server.crt").read_text()}, check=True)
        if not download and "--shared-browser" in sys.argv:
            subprocess.run(["node", str(ROOT / "server/test-shared-files.cjs"), str(port+1)], check=True)
        if not download and "--browser" in sys.argv:
            subprocess.run(["node", str(ROOT / "server/test-web-users.cjs"), str(port+1)], check=True)
    finally:
        proxy.terminate()
        proxy.wait(timeout=5)


if __name__ == "__main__":
    sandbox["main"](run)

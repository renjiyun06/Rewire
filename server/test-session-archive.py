"""Archive and pin tests on a disposable Pharo VM. Add --browser for the real web UI."""
import base64
from concurrent.futures import ThreadPoolExecutor
from http.client import HTTPConnection
import json
from pathlib import Path
import runpy
import secrets
import subprocess
import sys
import time

harness = runpy.run_path(str(Path(__file__).with_name("test-remote-activity.py")))


def run(port):
    def request(path, body=None, headers=None, status=200, peer=1):
        conn = HTTPConnection("127.0.0.1", port, timeout=8, source_address=(f"127.0.0.{peer}", 0))
        try:
            conn.request("GET" if body is None else "POST", path,
                         json.dumps(body) if body is not None else None,
                         {"Content-Type": "application/json", **(headers or {})})
            res = conn.getresponse()
            raw = res.read()
            assert res.status in (status if isinstance(status, tuple) else (status,)), (path, res.status, raw[:220])
            return json.loads(raw) if raw else None
        finally:
            conn.close()

    for _ in range(100):
        try:
            if request("/health")["status"] == "ok":
                break
        except OSError:
            time.sleep(.05)
    else:
        raise RuntimeError("Sandbox failed to start")

    def evaluate(code):
        result = request("/mcp", dict(jsonrpc="2.0", method="tools/call", id=1,
                         params=dict(name="rewire_eval", arguments=dict(code=code))))["result"]
        assert not result["isError"], result
        return result["content"][0]["text"]

    assert evaluate("Smalltalk imageDirectory parent basename") == "sandbox"
    assert evaluate("Rewire relay executionPeers: #('127.0.0.1' '127.0.0.3') webChat: 'devices'") == "true"
    name, instance, machine = "ArchiveTest", secrets.token_hex(16), secrets.token_hex(32)

    def agent(op, status=200, **args):
        return request("/agent", dict(agent=name, instance=instance, op=op, **args), status=status)

    def register(**capabilities):
        assert agent("hello", machine=machine, version="0.24.1", protocol="object-v1",
                     executionVersion=1, sessionControl=1, ready=True, **capabilities,
                     models=[dict(id="gpt-6.3-astra", efforts=["low", "high"], fast=True)])["ok"]

    register()
    main = agent("browse")["view"]["id"]
    sid = agent("browse", create="project")["view"]["id"]
    other = agent("browse", create="later")["view"]["id"]

    def web(body=None, status=200, key=sid, peer=1):
        return request("/node/sessions", body, {"X-Rewire": "node-sessions",
                       "X-Rewire-View": "chat-controls-v1", "X-Rewire-Session": key,
                       "Origin": f"http://127.0.0.1:{port}"}, status, peer)

    def entry(key=sid, archived=False):
        group = web(key=key)["groups"][0]
        rows = group["archivedSessions" if archived else "sessions"]
        assert all(s["id"] != key for s in group["sessions" if archived else "archivedSessions"])
        return next(s for s in rows if s["id"] == key)

    def move(restore=False, key=sid):
        return dict(op="unarchive" if restore else "archive", binding=entry(key, restore)["archiveBinding"])

    def pin(key=sid, remove=False):
        return dict(op="unpin" if remove else "pin", binding=entry(key)["pinBinding"])

    original_view = web()["view"]
    original_rows = agent("browse")["groups"][0]["sessions"]
    first = pin()
    web(first, 403, peer=2)
    assert entry(main)["pinOrder"] == 0 and entry(main)["pinBinding"]
    assert web(first, 409, main)["reason"] == "stale-pin"
    assert web(first, 409, other)["reason"] == "stale-pin"
    assert web(dict(first, extra=1), 409)["reason"] == "invalid-request"
    with ThreadPoolExecutor(max_workers=2) as pool:
        pair = list(pool.map(lambda _: web(first, (200, 409)), range(2)))
    assert sum(r.get("pinOrder") == 1 for r in pair) == 1
    assert sum(r.get("reason") == "stale-pin" for r in pair) == 1
    assert web(pin(other), key=other)["pinOrder"] > entry()["pinOrder"] > 0
    main_pin = pin(main)
    web(main_pin, 403, main, peer=2)
    assert web(main_pin, key=main)["pinOrder"] > entry(other)["pinOrder"]
    assert web(move(key=main), 409, main)["reason"] == "main-session"
    readonly = web(peer=2)["groups"][0]["sessions"]
    assert all("pinBinding" not in s for s in readonly)
    assert next(s["pinOrder"] for s in readonly if s["main"]) == entry(main)["pinOrder"] > 0
    assert web()["view"] == original_view
    assert agent("browse")["groups"][0]["sessions"] == original_rows
    assert web(pin(main, True), key=main)["pinOrder"] == 0
    assert web(main_pin, 409, main)["reason"] == "stale-pin"
    assert web(pin(remove=True))["pinOrder"] == 0
    assert web(first, 409)["reason"] == "stale-pin"
    assert web(pin(other, True), key=other)["pinOrder"] == 0
    assert agent("pin", id=sid, binding=pin()["binding"])["reason"] == "invalid-op"
    print("PASS web pins, independent bindings, concurrent clicks and legacy native rows", flush=True)

    register(sessionPin=1)

    def native_rows():
        return {s["id"]: s for s in agent("browse", id=main)["groups"][0]["sessions"]}

    rows = native_rows()
    assert rows[main]["pinBinding"] == entry(main)["pinBinding"] and rows[sid]["pinOrder"] == 0
    binding = rows[sid]["pinBinding"]
    assert agent("pin", id=main, binding=binding)["reason"] == "stale-pin"
    assert agent("pin", id=sid, binding=binding, message={})["reason"] == "invalid-request"
    assert agent("pin", id=other, binding=binding)["reason"] == "stale-pin"
    assert request("/agent", dict(agent=name, instance=secrets.token_hex(16), op="pin",
                                  id=sid, binding=binding))["reason"] == "register"
    receipt = agent("pin", id=sid, binding=binding)
    assert receipt["ok"] and receipt["id"] == sid and receipt["pinOrder"] == entry()["pinOrder"] == 1
    assert receipt["pinBinding"] == entry()["pinBinding"] != binding
    assert agent("pin", id=sid, binding=binding)["reason"] == "stale-pin"
    assert web(pin(other), key=other)["pinOrder"] > receipt["pinOrder"]
    rows = native_rows()
    assert rows[other]["pinOrder"] > rows[sid]["pinOrder"] > 0
    main_receipt = agent("pin", id=main, binding=rows[main]["pinBinding"])
    assert main_receipt["pinOrder"] == entry(main)["pinOrder"] > rows[other]["pinOrder"]
    assert agent("archive", id=main, binding=rows[main]["archiveBinding"])["reason"] == "main-session"
    assert web(pin(main, True), key=main)["pinOrder"] == 0
    assert agent("unpin", id=main, binding=main_receipt["pinBinding"])["reason"] == "stale-pin"
    assert web(pin(main), key=main)["pinOrder"] > rows[other]["pinOrder"]
    assert agent("unpin", id=main, binding=native_rows()[main]["pinBinding"])["pinOrder"] == 0
    assert entry(main)["pinOrder"] == 0
    print("PASS main pins in both directions, read-only rank, stale clicks and archive protection", flush=True)
    assert web(pin(remove=True))["pinOrder"] == 0
    assert agent("unpin", id=sid, binding=receipt["pinBinding"])["reason"] == "stale-pin"
    assert agent("unpin", id=other, binding=rows[other]["pinBinding"])["pinOrder"] == 0
    assert entry(other)["pinOrder"] == 0 and web()["view"] == original_view
    print("PASS registered desktop pins, shared web order, stale clicks and selection", flush=True)

    before = move()
    web(before, 403, peer=2)
    assert web(move(key=main), 409, main)["reason"] == "main-session"
    assert web(before, 409, other)["reason"] == "stale-archive"
    assert web(dict(before, extra=1), 409)["reason"] == "invalid-request"
    assert web(dict(before, op="unarchive"), 409)["reason"] == "stale-archive"
    assert not entry()["archivedAt"]
    print("PASS write permission, main session, explicit target and stale actions", flush=True)

    desktop = dict(id=sid, binding=before["binding"])
    assert web(pin())["pinOrder"] > 0
    unpin = pin(remove=True)
    assert agent("archive", id=main, binding=entry(main)["archiveBinding"])["reason"] == "main-session"
    assert agent("archive", **desktop, message={})["reason"] == "invalid-request"
    assert agent("archive", id=other, binding=before["binding"])["reason"] == "stale-archive"
    assert request("/agent", dict(agent=name, instance=secrets.token_hex(16), op="archive", **desktop))["reason"] == "register"
    receipt = agent("archive", **desktop)
    assert receipt["ok"] and receipt["id"] == sid and receipt["archivedAt"] > 0
    assert receipt["archiveBinding"] == entry(archived=True)["archiveBinding"]
    assert web(unpin, 409)["reason"] == "archived"
    assert agent("unpin", id=sid, binding=unpin["binding"])["reason"] == "archived"
    assert "pinBinding" not in entry(archived=True)
    assert web(before, 409)["reason"] == "stale-archive"
    assert agent("unarchive", **desktop)["reason"] == "stale-archive"
    assert agent("browse", id=sid)["groups"][0]["archivedSessions"][0]["id"] == sid
    restored = agent("unarchive", id=sid, binding=receipt["archiveBinding"])
    assert entry()["pinOrder"] == 0 and web(unpin, 409)["reason"] == "stale-pin"
    assert restored["archivedAt"] is None and restored["archiveBinding"] == entry()["archiveBinding"]
    before = move()
    print("PASS registered desktop archive, shared web directory and versioned restore", flush=True)

    def pause(op):
        view = web()["view"]
        web(dict(op=op, binding=view["binding"], controlVersion=view["control"]["version"]))

    pause("pause")
    draft = dict(binding=web()["view"]["binding"], request=secrets.token_hex(16))
    content = base64.b64encode(b"abc").decode()
    assert web(dict(draft, op="web-block", kind="file", position=2, offset=0,
                    size=3, data=content))["ok"]
    text = "保留这份记录"
    parts = [dict(kind="text", text=text), dict(kind="file", size=3, name="test.txt")]
    web(dict(draft, op="web-send", parts=parts, text=text))
    assert web(move(), 409)["reason"] == "busy"
    assert agent("archive", id=sid, binding=move()["binding"])["reason"] == "busy"
    pause("resume")
    lease = agent("take")
    token = dict(id=lease["call"]["id"], lease=lease["lease"])
    thread = secrets.token_hex(16)
    assert agent("started", **token, thread=thread, turn="test")["ok"]
    assert web(move(), 409)["reason"] == "busy"
    running = web()["view"]
    assert agent("pin", id=sid, binding=native_rows()[sid]["pinBinding"])["pinOrder"] > 0
    assert entry()["pinOrder"] > 0
    assert web()["view"]["binding"] == running["binding"]
    assert web()["view"]["revision"] == running["revision"]
    assert evaluate(f"(Rewire call: '{token['id']}') return: '测试完成'") == "true"
    assert web(move(), 409)["reason"] == "busy"
    assert agent("done", **token)["ok"]
    assert web(before, 409)["reason"] == "stale-archive"
    original = web()["view"]
    print("PASS paused queue, running call, pending worker release and former directory revision", flush=True)

    archive = move()
    assert web(archive)["archivedAt"] > 0
    assert web(archive, 409)["reason"] == "stale-archive"
    archived = web()["view"]
    assert archived["turns"] == original["turns"] and not archived["canStartContext"]
    assert original["binding"] != archived["binding"]
    assert archived["execution"]["current"] == original["execution"]["current"]
    assert web(dict(op="web-media", asset=archived["turns"][0]["parts"][1]["id"],
                    binding=archived["binding"], offset=0))["data"] == content
    message = dict(request=secrets.token_hex(16), binding=archived["binding"], text="reject")
    for op in [None, "web-send", "web-block", "web-retry", "new-context", "resume", "appearance"]:
        packet = dict(message, op=op) if op else message
        assert web(packet, 409)["reason"] == "archived"
    assert agent("browse", id=sid, message=message)["reason"] == "archived"
    assert agent("sessions", key="project", message=dict(text="x", request=secrets.token_hex(16)))["reason"] == "archived"
    assert agent("retry-speech", id=sid)["reason"] == "archived"
    assert "project" not in agent("sessions", key="main")["sessions"]
    assert all(s["id"] != sid for s in agent("browse")["groups"][0]["sessions"])
    assert evaluate(f"""| s result ready |
        s := Rewire sessionAt: '{sid}'.
        ready := Semaphore new.
        [ result := {{ [s ask: 'x'] on: Error do: [:e | e messageText].
            [s askAsync: 'x'] on: Error do: [:e | e messageText].
            [s archiveTest: 'x'] on: Error do: [:e | e messageText].
            [Rewire relay submit: (RwInvocation for: s prompt: 'x')] on: Error do: [:e | e messageText] }}.
          ready signal ] fork.
        (ready waitTimeoutSeconds: 2) ifTrue: [self error: 'blocked archived caller'].
        result allSatisfy: [:v | v = '会话已归档']""") == "true"
    assert web()["view"]["turns"] == original["turns"]
    assert evaluate("(Rewire relay status at: 'pending') isEmpty") == "true"
    print("PASS history, media download and rejection of web, agent, retry and Smalltalk calls", flush=True)

    undo = move(True)
    assert web(undo)["archivedAt"] is None
    assert web(archive, 409)["reason"] == "stale-archive"
    stale = dict(message, binding=original["binding"])
    assert web(stale, 409)["reason"] == "reconnected"
    current = agent("browse", id=sid, includeLocalThread=True)["view"]
    assert current["localThreadId"] == thread and current["turns"] == original["turns"]
    assert not current["pending"]
    fresh = dict(message, binding=current["binding"], text="恢复后继续", request=secrets.token_hex(16))
    assert web(fresh)["view"]["pending"]
    lease = agent("take")
    assert lease["call"]["thread"] == thread
    token = dict(id=lease["call"]["id"], lease=lease["lease"])
    assert agent("started", **token, thread=thread, turn="resumed")["ok"]
    assert evaluate(f"(Rewire call: '{token['id']}') return: '继续工作'") == "true"
    assert agent("done", **token)["ok"]
    turns = web()["view"]["turns"]
    assert turns[:-1] == original["turns"] and turns[-1]["answer"] == "继续工作"
    # Exactly one simultaneous contender can enqueue or archive.
    packet = move()
    with ThreadPoolExecutor(max_workers=2) as pool:
        a, b = pool.map(lambda p: web(p, (200, 409)), [packet, dict(message, binding=current["binding"])])
    if a.get("ok"):
        assert b["reason"] == "archived"
        web(move(True))
    else:
        assert a["reason"] == "busy" and b["view"]["pending"]
        item = agent("take")
        assert agent("fail", id=item["call"]["id"], lease=item["lease"], text="sandbox")["ok"]
    assert agent("leave")["ok"]
    assert web(pin())["pinOrder"] > 0
    assert web(move(key=other), key=other)["archivedAt"]
    assert web(move(True, other), key=other)["archivedAt"] is None
    register()
    assert web()["view"]["id"] == sid
    assert entry()["pinOrder"] > 0 and web(pin(remove=True))["pinOrder"] == 0
    print("PASS restoration, stale send, no replay, concurrent submission and offline moves", flush=True)
    # The two hosts even have a session with the same name. Ranking must stay local.
    second = dict(agent="SecondHost", instance=secrets.token_hex(16))
    assert request("/agent", dict(second, op="hello", machine=secrets.token_hex(32), version="0.25.2",
                                  protocol="object-v1", ready=True), peer=3)["ok"]
    twin = request("/agent", dict(second, op="browse", create="project"), peer=3)["view"]["id"]
    twin_row = next(s for s in web()["groups"][1]["sessions"] if s["id"] == twin)
    assert web(dict(op="pin", binding=twin_row["pinBinding"]), key=twin)["pinOrder"] == 1
    assert entry()["pinOrder"] == 0
    assert web(pin())["pinOrder"] == 1
    assert web(pin(remove=True))["pinOrder"] == 0
    print("PASS pin while running, offline/reconnect, archive clears pin, per-host order", flush=True)
    if "--browser" in sys.argv:
        for i in range(24):
            last = request("/agent", dict(second, op="browse", create=f"session-number-{i:02}"), peer=3)["view"]["id"]
        subprocess.run(["node", str(Path(__file__).with_name("test-web-archive.cjs")),
                        str(port), sid, other, twin, last, main], check=True)


if __name__ == "__main__":
    harness["main"](run)

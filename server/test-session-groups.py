"""Virtual session groups on a disposable relay. Add --browser for desktop and phone."""
from concurrent.futures import ThreadPoolExecutor
from http.client import HTTPConnection
import json
from pathlib import Path
import runpy
import secrets
import subprocess
import sys
import time

HERE = Path(__file__).resolve().parent


def run(port):
    def request(path, body=None, headers=None, status=200, peer=1):
        conn = HTTPConnection("127.0.0.1", port, timeout=8, source_address=(f"127.0.0.{peer}", 0))
        try:
            conn.request("POST" if body else "GET", path, json.dumps(body) if body else None,
                         {"Content-Type": "application/json", **(headers or {})})
            response = conn.getresponse()
            raw = response.read()
            assert response.status in (status if isinstance(status, tuple) else (status,)), (
                path, response.status, raw[:200])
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
        raise RuntimeError("Test VM failed to start")

    def evaluate(code):
        result = request("/mcp", dict(jsonrpc="2.0", method="tools/call", id=1,
                         params=dict(name="rewire_eval", arguments=dict(code=code))))["result"]
        assert not result["isError"], result
        return result["content"][0]["text"]

    assert evaluate("Smalltalk imageDirectory parent basename") == "sandbox"
    assert evaluate("Rewire relay executionPeers: #('127.0.0.1' '127.0.0.3') webChat: 'devices'") == "true"

    def register(name, peer, machine, groups=False):
        credentials = dict(agent=name, instance=secrets.token_hex(16))

        def send(op, **args):
            return request("/agent", dict(credentials, op=op, **args), peer=peer)

        assert send("hello", machine=machine, version="0.29.0" if groups else "0.27.1",
                    protocol="object-v1", ready=True, sessionPin=1, sessionGroups=int(groups),
                    executionVersion=1, sessionControl=1,
                    models=[dict(id="gpt-6.3-astra", efforts=["low", "high"], fast=True)])["ok"]
        return send

    machine = secrets.token_hex(32)
    desk = register("Office", 1, machine)
    remote = register("Studio", 3, secrets.token_hex(32), groups=True)
    main = desk("browse")["view"]["id"]
    sid = desk("browse", create="login")["view"]["id"]
    twin = remote("browse", create="login")["view"]["id"]

    def web(body=None, status=200, key=main, peer=1):
        return request("/node/sessions", body, {"X-Rewire": "node-sessions",
                       "X-Rewire-View": "chat-controls-v1", "X-Rewire-Session": key,
                       "Origin": f"http://127.0.0.1:{port}"}, status, peer)

    def host():
        return next(g for g in web()["groups"] if any(s["id"] == main for s in g["sessions"]))

    def outline():
        return host()["outline"]

    def edit(op, status=200, **kwargs):
        return web(dict(op=op, binding=outline()["binding"], **kwargs), status)

    before = web(key=sid)["view"]
    def order(item, parent="", anchor="", edge="inside", status=200):
        return edit("order-row", status, item=item, parent=parent, anchor=anchor, edge=edge)

    assert order(sid, anchor=main, edge="before")["outline"]["orders"][""] == [sid, main]
    assert order(sid, anchor=main, edge="after")["outline"]["orders"][""] == [main, sid]
    untouched = outline()
    assert order(sid, anchor=sid, edge="before", status=409)["reason"] == "invalid-request"
    assert order(twin, anchor=main, edge="before", status=409)["reason"] == "missing"
    assert order(main, anchor=twin, edge="after", status=409)["reason"] == "stale-group"
    assert order(main, parent="ghost", status=409)["reason"] == "stale-group"
    assert outline() == untouched and web(key=sid)["view"] == before
    print("PASS order without groups, relative insertions and rejection of foreign anchors", flush=True)
    assert "outline" not in desk("browse")["groups"][0]
    assert "binding" not in web(peer=2)["groups"][0]["outline"]
    first = dict(op="create-group", parent="", name="账号系统", binding=outline()["binding"])
    web(first, 403, peer=2)
    assert web(first, 409, key=sid)["reason"] == "missing"
    assert web(dict(first, extra=0), 409)["reason"] == "invalid-request"
    for invalid in ["", " a", "a\nb", "a"*65, None, []]:
        assert web(dict(first, name=invalid), 409)["reason"] == "invalid-group-name"
    with ThreadPoolExecutor(max_workers=2) as pool:
        results = list(pool.map(lambda _: web(first, (200, 409)), range(2)))
    assert sum(r.get("reason") == "stale-group" for r in results) == 1
    parent = next(r["folder"] for r in results if r.get("ok"))
    child = edit("create-group", parent=parent, name="需求整理")["folder"]
    assert edit("create-group", 409, parent=parent, name="需求整理")["reason"] == "group-exists"
    assert edit("move-group", 409, folder=parent, parent=child)["reason"] == "group-cycle"
    assert edit("group-session", 409, folder=child, session=twin)["reason"] == "missing"
    assert edit("group-session", 409, folder="wrong", session=sid)["reason"] == "stale-group"
    assert edit("group-session", folder=child, session=sid)["outline"]["members"] == {sid: child}
    assert sid not in outline()["orders"][""]
    assert order(parent, parent=child, status=409)["reason"] == "group-cycle"
    assert order(main, parent=child, anchor=sid, edge="after")["outline"]["orders"][child] == [sid, main]
    assert order(main, anchor=parent, edge="before")["outline"]["orders"][""] == [main, parent]
    assert web(key=sid)["view"] == before
    assert web(peer=2)["groups"][0]["outline"]["members"] == {sid: child}
    print("PASS per-host membership, permissions, stale writes, cycle and name validation", flush=True)

    packet = dict(op="create-session", name="检查登录超时", icon="chat", folder=child,
                  outlineBinding=outline()["binding"], binding=host()["createBinding"])
    edit("rename-group", folder=child, name="Bug 修复")
    assert web(packet, 409)["reason"] == "stale-group"
    assert not any(s["name"] == packet["name"] for s in host()["sessions"])
    created = web(dict(packet, outlineBinding=outline()["binding"]))["view"]["id"]
    assert outline()["members"][created] == child
    assert edit("move-group", folder=child, parent="")["ok"]
    assert edit("move-group", folder=child, parent=parent)["ok"]
    assert web(dict(op="archive", binding=next(s["archiveBinding"] for s in host()["sessions"]
                                               if s["id"] == created)), key=created)["ok"]
    assert edit("group-session", 409, folder="", session=created)["reason"] == "archived"
    assert order(created, status=409)["reason"] == "archived"
    assert order(sid, parent=child, anchor=created, edge="before", status=409)["reason"] == "stale-group"
    assert edit("dissolve-group", folder=child)["outline"]["members"] == {sid: parent, created: parent}
    assert web(dict(op="unarchive", binding=host()["archivedSessions"][0]["archiveBinding"]), key=created)["ok"]
    assert desk("leave")["ok"]
    assert edit("group-session", folder="", session=sid)["outline"]["members"] == {created: parent}
    offline_order = order(sid, anchor=main, edge="before")["outline"]["orders"]
    desk = register("Office", 1, machine)
    assert outline()["orders"] == offline_order
    assert outline()["members"] == {created: parent}
    assert "outline" not in desk("browse")["groups"][0]
    print("PASS atomic grouped creation, archive, promotion and offline reorganization", flush=True)
    active = web(key=sid)["view"]
    message = dict(binding=active["binding"], text="仅在测试镜像运行", request=secrets.token_hex(16))
    assert web(message, key=sid)["view"]["pending"]
    lease = desk("take")
    token = dict(id=lease["call"]["id"], lease=lease["lease"])
    assert desk("started", **token, thread="sandbox", turn="testing")["ok"]
    busy = web(key=sid)["view"]
    assert order(sid, parent=parent, anchor=created, edge="after")["outline"]["orders"][parent] == [created, sid]
    assert web(key=sid)["view"] == busy
    assert evaluate(f"(Rewire call: '{token['id']}') return: '测试已完成'") == "true"
    assert desk("done", **token)["ok"]
    assert edit("dissolve-group", folder=parent)["outline"]["members"] == {}
    assert parent not in outline()["orders"] and parent not in outline()["orders"][""]
    assert web(key=sid)["view"]["turns"][-1]["answer"] == "测试已完成"
    print("PASS move during a running turn without changing the session, lease or history", flush=True)
    def desktop_host(owner):
        return next(g for g in remote("browse")["groups"]
                    if any(s["id"] == owner and s["main"] for s in g["sessions"]))

    remote_main = remote("browse")["view"]["id"]
    def change(op, owner=main, **fields):
        return remote(op, owner=owner, binding=desktop_host(owner)["outline"]["binding"], **fields)

    assert desktop_host(main)["outline"] == outline()
    assert "pinBinding" not in desktop_host(main)["sessions"][0]
    assert desk("create-group", owner=main, parent="", name="旧版", binding=outline()["binding"])["reason"] == "invalid-op"
    assert change("create-group", parent="", name="禁用", extra=True)["reason"] == "invalid-request"
    old = outline()["binding"]
    tree = change("create-group", parent="", name="桌面测试")["folder"]
    assert remote("rename-group", owner=main, binding=old, folder=tree, name="过期")["reason"] == "stale-group"
    sub = edit("create-group", parent=tree, name="网页新建")["folder"]
    assert change("order-row", item=tree, parent=sub, anchor="", edge="inside")["reason"] == "group-cycle"
    assert change("group-session", session=twin, folder=sub)["reason"] == "missing"
    assert change("group-session", session=main, folder=sub)["ok"]
    assert change("order-row", item=sid, parent=sub, anchor=main, edge="before")["ok"]
    assert outline()["orders"][sub] == [sid, main]
    assert change("rename-group", folder=sub, name="新名称")["ok"]
    assert change("move-group", folder=sub, parent="")["ok"]
    for owner, folder in [(main, sub), (remote_main, change("create-group", remote_main, parent="", name="本机")["folder"])]:
        g = desktop_host(owner)
        dest = dict(owner=owner, name="组内新建", icon="chat", folder=folder)
        if owner != remote_main:
            dest["binding"] = g["createBinding"]
            assert remote("create-session", **dict(dest, binding="old"), outlineBinding=g["outline"]["binding"])["reason"] == "reconnected"
        assert remote("create-session", **dest, outlineBinding=old)["reason"] == "stale-group"
        assert not any(r["name"] == dest["name"] for r in desktop_host(owner)["sessions"])
        result = remote("create-session", **dest, outlineBinding=g["outline"]["binding"])
        key = result["view"]["id"]
        assert desktop_host(owner)["outline"]["members"][key] == folder
        assert change("dissolve-group", owner, folder=folder)["ok"]
        assert key not in desktop_host(owner)["outline"]["members"]
    assert change("dissolve-group", folder=tree)["ok"]
    assert desktop_host(main)["outline"] == outline()
    assert remote("browse")["view"]["id"] == remote_main
    print("PASS desktop and web share order, groups, atomic local/remote creation and conflict checks", flush=True)
    if "--browser" in sys.argv:
        # The combined desktop and touch runs outlive the 15-second node lease.
        with ThreadPoolExecutor(max_workers=1) as pool:
            tests = pool.submit(subprocess.run, ["node", str(HERE / "test-web-groups.cjs"),
                                str(port), main, sid, created, twin], check=True)
            while not tests.done():
                assert desk("take")["call"] is None
            tests.result()


if __name__ == "__main__":
    runpy.run_path(str(HERE / "test-remote-activity.py"))["main"](run)

"""Read-only projects. Test routing on an isolated VM. Set REWIRE_PROJECT_NODE
to the rewire_core test binary to exercise a real node and optionally --browser."""
from concurrent.futures import ThreadPoolExecutor
from http.client import HTTPConnection
import base64
import json
import os
from pathlib import Path
import runpy
import secrets
import subprocess
import sys
import tempfile
import time

HERE = Path(__file__).resolve().parent


def run(port):
    def http(path, body=None, headers=None, peer=1, status=200):
        conn = HTTPConnection("127.0.0.1", port, timeout=10, source_address=(f"127.0.0.{peer}", 0))
        try:
            conn.request("POST" if body else "GET", path, json.dumps(body) if body else None,
                         {"Content-Type": "application/json", **(headers or {})})
            res = conn.getresponse()
            raw = res.read()
            assert res.status == status, (path, res.status, raw[:300])
            return json.loads(raw) if raw else None
        finally:
            conn.close()

    for _ in range(100):
        try:
            if http("/health")["status"] == "ok":
                break
        except OSError:
            time.sleep(.05)
    else:
        raise RuntimeError("Test VM failed to start")
    def evaluate(code):
        r = http("/mcp", dict(jsonrpc="2.0", method="tools/call", id=1,
                 params=dict(name="rewire_eval", arguments=dict(code=code))))["result"]
        assert not r["isError"], r
        return r["content"][0]["text"]

    assert evaluate("Smalltalk imageDirectory parent basename") == "sandbox"
    assert evaluate("Rewire relay executionPeers: #('127.0.0.1' '127.0.0.3' '127.0.0.4') webChat: 'devices'") == "true"
    def register(peer, version=1):
        ident = dict(agent="Desk", instance=secrets.token_hex(16))
        def send(op, **data):
            return http("/agent", dict(ident, op=op, **data), peer=peer)
        assert send("hello", version="0.31.0" if peer == 3 else "0.30.0", machine=str(peer)*64, protocol="object-v1",
                    sessionGroups=1, projectGroups=int(peer == 3), projectVersion=version, ready=True, executionVersion=1,
                    models=[dict(id="gpt-6.3-astra", efforts=["low", "high"], fast=True)])["ok"]
        return send

    desk, producer = register(3), register(4)
    target = producer("browse")["view"]["id"]
    local = desk("browse")["view"]["id"]
    def web(owner=target, body=None, status=200, peer=1):
        return http("/node/sessions", body, {"X-Rewire": "node-sessions",
                    "X-Rewire-View": "chat-controls-v1", "X-Rewire-Session": owner,
                    "Origin": f"http://127.0.0.1:{port}"}, peer, status)
    def group(view, owner):
        return next(g for g in view["groups"] if any(s["id"] == owner for s in g["sessions"]))
    binding = group(web(), target)["projectBinding"]
    pick = dict(op="project-pick", binding=binding, path="", offset=0)
    create = dict(op="project-create", binding=binding, name="项目一", path="/projects", icon="code")
    assert "projects" not in group(web(peer=2), target)
    web(target, pick, 403, 2)
    assert web(target, dict(pick, binding="expired"), 409)["reason"] == "reconnected"
    assert web(target, dict(pick, extra=False), 409)["reason"] == "invalid-request"
    assert web(target, dict(create, name=""), 409)["reason"] == "invalid-appearance"
    assert web(target, dict(create, icon="unknown"), 409)["reason"] == "invalid-appearance"
    page = dict(path="/projects", parent="", separator="/", items=[], next=None, skipped=False)
    with ThreadPoolExecutor(max_workers=4) as pool:
        a = pool.submit(web, target, create)
        q = producer("take")["projectRequest"]
        assert q["action"] == "check"
        assert not desk("project-reply", key=q["key"], page=page)["ok"]
        assert not producer("project-reply", key=q["key"], page=dict(page, bytes="bad"))["ok"]
        assert producer("project-reply", key=q["key"], page=page)["ok"]
        entry = a.result()["project"]
        assert not producer("project-reply", key=q["key"], page=page)["ok"]
        assert group(desk("browse"), target)["projects"] == [entry]
        assert not group(web(), local)["projects"]
        listing = dict(op="project-list", binding=binding, parts=["docs"], project=entry["id"], offset=0)
        read = dict(op="project-read", binding=binding, parts=["notes.md"], project=entry["id"])
        assert "projectRead" not in group(web(), target)
        assert web(target, read, 409)["reason"] == "preview-legacy"
        web(target, read, 403, 2)
        for bad in [dict(parts=[".."]), dict(parts=["a/b"]), dict(path="/"), dict(offset=-1)]:
            assert web(target, dict(listing, **bad), 409)["reason"] == "invalid-request"
        assert web(local, dict(listing, binding=group(web(), local)["projectBinding"]), 409)["reason"] == "project-missing"
        a = pool.submit(web, target, listing)
        b = pool.submit(desk, **dict(listing, owner=target, parts=["src"]))
        queued = [producer("take")["projectRequest"] for _ in range(2)]
        for q in reversed(queued):
            assert q["path"] == "/projects"
            assert producer("project-reply", key=q["key"], page=dict(page, items=[[q["parts"][0], "file"]]))["ok"]
        assert a.result()["page"]["items"] == [["docs", "file"]]
        assert b.result()["page"]["items"] == [["src", "file"]]
        assert "items" not in group(web(), target)["projects"][0]
        a = pool.submit(web, target, dict(create, name="unreadable"), 409)
        q = producer("take")["projectRequest"]
        producer("project-reply", key=q["key"], error="project-denied")
        assert a.result()["reason"] == "project-denied"
    project = entry["id"]
    def host():
        return group(web(), target)
    def tree():
        return host()["outline"]
    def organize(op, status=200, **args):
        return web(target, dict(op=op, binding=tree()["binding"], **args), status)
    assert tree()["folders"] == [dict(id=project, name=entry["name"], parent="", project=True)]
    assert group(desk("browse"), target)["outline"] == tree()
    assert not group(producer("browse"), target)["outline"]["folders"]
    before = tree()
    thumb = "rgba36:" + "////" * (36 * 36 * 4 // 3)
    change = dict(op="project-icon", binding=before["binding"], project=project, iconVersion=0, icon=thumb)
    web(target, change, 403, 2)
    assert web(target, dict(change, binding="old"), 409)["reason"] == "stale-group"
    assert web(target, dict(change, path="/other"), 409)["reason"] == "invalid-request"
    assert web(local, dict(change, binding=group(web(), local)["outline"]["binding"]), 409)["reason"] == "project-missing"
    for invalid in ["unknown", "rgba36:", thumb[:-1]+"!", "https://example.org/logo", 12]:
        assert web(target, dict(change, icon=invalid), 409)["reason"] == "invalid-appearance"
    assert host()["projects"] == [entry]
    saved = web(target, change)["project"]
    assert saved == dict(entry, icon=thumb, iconVersion=1)
    assert web(target, dict(change, icon="code"), 409)["reason"] == "stale-project"
    assert group(desk("browse"), target)["projects"] == [saved] and tree() == before
    assert thumb not in str(group(web(peer=2), target))
    entry = saved
    print("PASS project thumbnails, preset validation, permissions, host isolation and stale saves", flush=True)
    packet = dict(op="create-session", binding=host()["createBinding"], name="项目内直接新建", icon="chat",
                  folder=project, outlineBinding=tree()["binding"])
    outer = organize("create-group", parent=project, name="研发")["folder"]
    inner = organize("create-group", parent=outer, name="需求")["folder"]
    assert web(target, packet, 409)["reason"] == "stale-group"
    assert len(host()["sessions"]) == 1
    sid = web(target, dict(packet, outlineBinding=tree()["binding"]))["view"]["id"]
    assert tree()["members"] == {sid: project}
    other = desk(**dict(packet, name="桌面内新建", owner=target, folder=inner,
                        outlineBinding=tree()["binding"]))["view"]["id"]
    assert tree()["members"][other] == inner
    assert organize("order-row", parent=project, item=sid, anchor=outer, edge="before")["outline"]["orders"][project] == [sid, outer]
    before = tree()
    for op, args in [("dissolve-group", {}), ("rename-group", dict(name="不可改")), ("move-group", dict(parent=outer))]:
        assert organize(op, 409, folder=project, **args)["reason"] == "stale-group"
    assert organize("order-row", 409, item=project, parent=outer, anchor="", edge="inside")["reason"] == "missing"
    assert organize("move-group", 409, folder=outer, parent=inner)["reason"] == "group-cycle"
    assert organize("group-session", 409, session=local, folder=project)["reason"] == "missing"
    assert web(local, dict(op="create-group", binding=group(web(), local)["outline"]["binding"],
                           parent=project, name="外部"), 409)["reason"] == "stale-group"
    assert tree() == before
    restricted = group(web(peer=2), target)
    assert "binding" not in restricted["outline"] and "projects" not in restricted
    assert entry["name"] not in str(restricted) and entry["path"] not in str(restricted)
    assert group(producer("browse"), target)["outline"]["folders"][-1]["id"] == project
    assert organize("order-row", item=outer, parent="", anchor="", edge="inside")["ok"]
    assert tree()["members"][other] == inner and tree()["orders"][project] == [sid]
    assert desk("order-row", owner=target, binding=tree()["binding"], item=outer, parent=project,
                anchor="", edge="inside")["ok"]
    assert group(desk("browse"), target)["outline"] == tree()
    assert organize("dissolve-group", folder=outer)["ok"]
    assert next(f for f in tree()["folders"] if f["id"] == inner)["parent"] == project
    archived = next(s for s in host()["sessions"] if s["id"] == other)
    assert web(other, dict(op="archive", binding=archived["archiveBinding"]))["ok"]
    assert organize("dissolve-group", folder=inner)["outline"]["members"][other] == project
    assert web(other, dict(op="unarchive", binding=host()["archivedSessions"][0]["archiveBinding"]))["ok"]
    assert tree()["members"][other] == project
    assert len([s for s in host()["sessions"] if s["id"] == other]) == 1
    print("PASS direct and nested session creation, whole-group moves, ordering, protected roots and read-only views", flush=True)
    active = web(sid)["view"]
    assert web(sid, dict(binding=active["binding"], text="临时测试", request=secrets.token_hex(16)))["view"]["pending"]
    lease = producer("take")
    token = dict(id=lease["call"]["id"], lease=lease["lease"])
    assert producer("started", **token, thread="sandbox", turn="testing")["ok"]
    before_move = web(sid)["view"]
    assert organize("group-session", session=sid, folder="")["ok"]
    assert organize("order-row", item=sid, parent=project, anchor=other, edge="after")["ok"]
    assert web(sid)["view"] == before_move
    assert evaluate(f"(Rewire call: '{token['id']}') return: '测试已完成'") == "true"
    assert producer("done", **token)["ok"]
    assert web(sid)["view"]["turns"][-1]["answer"] == "测试已完成"
    print("PASS archived children stay in the project, moving a live turn preserves its lease and reply", flush=True)
    assert producer("leave")["ok"]
    assert organize("group-session", session=sid, folder="")["ok"]
    assert organize("group-session", session=sid, folder=project)["ok"]
    assert tree()["members"][sid] == project
    assert group(desk("browse"), target)["outline"] == tree()
    assert group(web(), target)["projects"] == [entry]
    before = tree()
    entry = organize("project-icon", project=project, iconVersion=1, icon="book")["project"]
    assert entry["icon"] == "book" and entry["iconVersion"] == 2 and tree() == before
    assert group(desk("browse"), target)["projects"] == [entry]
    edit_icon = dict(owner=target, project=project, binding=before["binding"], iconVersion=2, icon=thumb)
    assert desk("project-icon", **dict(edit_icon, path="/other"))["reason"] == "invalid-request"
    assert desk("project-icon", **dict(edit_icon, binding="old"))["reason"] == "stale-group"
    entry = desk("project-icon", **edit_icon)["project"]
    assert entry["iconVersion"] == 3 and entry["icon"] == thumb
    assert host()["projects"] == [entry] and tree() == before
    assert desk("project-icon", **dict(edit_icon, icon="code"))["reason"] == "stale-project"
    assert organize("project-icon", 409, project=project, iconVersion=2, icon="code")["reason"] == "stale-project"
    print("PASS offline desktop and web share project thumbnails and reject stale edits", flush=True)
    assert web(target, listing, 409)["reason"] == "host-offline"
    old = register(4, 0)
    assert old("project-icon", **edit_icon)["reason"] == "invalid-op"
    assert web(target, pick, 409)["reason"] == "project-legacy"
    assert "projects" not in group(old("browse"), target)
    assert old("leave")["ok"]
    print("PASS permissions, stable ownership, out-of-order reads, denial, offline and legacy nodes", flush=True)

    binary = os.environ.get("REWIRE_PROJECT_NODE")
    if not binary:
        if "--browser" in sys.argv:
            raise ValueError("Set REWIRE_PROJECT_NODE for browser tests")
        return
    with tempfile.TemporaryDirectory() as temp:
        root = Path(temp) / "研发"
        (root / "demo/src").mkdir(parents=True)
        (root / "demo/docs").mkdir()
        (root / "demo/notes.md").write_text("secret file body")
        (root / "demo/src/入口.rs").touch()
        (root / "demo/external").symlink_to(root.parent, target_is_directory=True)
        (root / "many").mkdir()
        for i in range(78):
            (root / "many" / str(i)).touch()
        proc = subprocess.Popen([binary, "projects::tests::project_node", "--ignored", "--exact"],
                                env=dict(os.environ, REWIRE_PROJECT_TEST_PORT=str(port),
                                         REWIRE_PROJECT_ROOTS=str(root)))
        try:
            for _ in range(100):
                g = next((g for g in web()["groups"] if g["agent"] == "ProjectNode"), None)
                if g:
                    break
                time.sleep(.05)
            assert g
            owner, token = g["sessions"][0]["id"], g["projectBinding"]
            def action(packet, status=200, **changes):
                return web(owner, dict({**packet, "binding":token}, **changes), status)
            assert action(pick)["page"]["items"] == [[str(root), "dir"]]
            assert action(pick, path=str(root))["page"]["items"] == [["demo", "dir"], ["many", "dir"]]
            for path in [temp, root / "demo/external", root / "demo/notes.md", root / "gone"]:
                assert action(create, 409, path=str(path))["reason"] in ("project-denied", "project-missing")
            item = action(create, path=str(root / "demo"))["project"]
            assert action(create, path=str(root / "demo"))["project"] == item
            assert action(create, 409, path=str(root))["reason"] == "project-exists"
            listing.update(project=item["id"],parts=[],binding=token)
            first = desk(**listing,owner=owner)
            assert first["page"]["items"] == [["docs","dir"],["src","dir"],["notes.md","file"],["external","link"]]
            assert "secret file body" not in json.dumps(first)
            assert action(listing,parts=["src"])["page"]["items"] == [["入口.rs","file"]]
            assert g["projectRead"] and group(desk("browse"), owner)["projectRead"]
            read.update(project=item["id"], binding=token)
            for bad in [dict(parts=[]),dict(offset=0),dict(path="/"),dict(parts=["..","file"]),
                        dict(parts=["bad/name"]),dict(parts=["file"], binding="stale")]:
                assert action(read,409,**bad)["reason"] in ("invalid-request","reconnected")
            web(owner, read, 403, 2)
            assert action(read,409,parts=["external","file"])["reason"] in ("project-denied","project-missing")
            assert action(read,409,parts=["unknown"])["reason"] == "project-missing"
            text = action(read)["page"]
            assert text["kind"] == "text" and base64.b64decode(text["data"]) == b"secret file body"
            assert desk(**read,owner=owner)["page"] == text
            assert action(read,parts=["src","入口.rs"])["page"] == {"kind":"text","data":""}
            sample = root / "demo" / "test.bin"
            for content, reason in [(b"\x00abc","file-unsupported"),(b"A"*262145,"file-size")]:
                sample.write_bytes(content)
                assert action(read,409,parts=["test.bin"])["reason"] == reason
            sample.write_bytes(b"B"*262144)
            assert len(base64.b64decode(action(read, parts=["test.bin"])["page"]["data"])) == 262144
            sample.unlink()
            assert "secret file body" not in json.dumps(web(owner))
            print("PASS explicit bounded project reads, protected paths, desktop and web, empty / binary / large files",flush=True)
            assert action(listing,409,parts=["external"])["reason"] in ("project-denied","project-missing")
            many = action(create, name="大目录", path=str(root / "many"))["project"]
            p1 = action(listing, project=many["id"])["page"]
            p2 = action(listing, project=many["id"], offset=p1["next"])["page"]
            assert len(set(x[0] for x in p1["items"] + p2["items"])) == 78 and p2["next"] is None
            print("PASS real Rust node without an executor, metadata only, paging and filesystem boundary", flush=True)
            if "--browser" in sys.argv:
                for name in ("app.js", "client.TS", "Main.java", "guide.md", "item.d.ts", "App.tsx",
                             "view.jsx", "build.py", "style.css", "page.html", "main.go", "Dockerfile",
                             ".gitignore", "package.json", "tsconfig.json", "data.json", "未知.weirdext"):
                    (root / "demo/src" / name).touch()
                parent = ""
                for name in ("会话分组", "嵌套分组"):
                    binding = group(web(owner), owner)["outline"]["binding"]
                    parent = web(owner, dict(op="create-group", binding=binding, parent=parent, name=name))["folder"]
                for name in ("说明.PDF", "表格.xlsx", "演示.pptx", "照片.png", "归档.tar.gz",
                             "音乐.mp3", "视频.mp4", "LICENSE"):
                    (root / "demo/docs" / name).touch()
                (root / "demo/notes.md").write_text(
                    "# 项目说明\n\n请在 `src` 中查看 **示例代码**。\n\n"
                    "## 运行示例\n\n```typescript\nconst greet = (name: string) => '你好，' + name;\n```\n\n"
                    "| 文件 | 说明 |\n| --- | --- |\n| client.TS | 客户端 |\n| 入口.rs | 主程序 |\n"
                    "\n<script>window.injected=1</script>\n")
                (root / "demo/src/client.TS").write_text(
                    "// 返回问候语\nexport function greet(name: string) {\n  return '你好，' + name;\n}\n")
                (root / "demo/src/page.html").write_text("<script>window.injected=1</script>")
                (root / "demo/src/示例.st").write_text("greeting: name\n    ^ '你好，', name")
                (root / "demo/docs/照片.png").write_bytes((HERE.parent / "client/assets/rewire.png").read_bytes())
                (root / "demo/docs/说明.PDF").write_bytes(b"%PDF-1.4\x00")
                ready = register(4)
                try:
                    # Keep the conversation node online alongside the Rust filesystem node.
                    with ThreadPoolExecutor(max_workers=1) as pool:
                        tests = pool.submit(subprocess.run, ["node", str(HERE / "test-web-projects.cjs"),
                                            str(port), owner, local, str(root), entry["id"]], check=True)
                        while not tests.done():
                            assert ready("take")["call"] is None
                        tests.result()
                finally:
                    ready("leave")
        finally:
            proc.terminate()
            proc.wait(timeout=5)


if __name__ == "__main__":
    runpy.run_path(str(HERE / "test-remote-activity.py"))["main"](run)

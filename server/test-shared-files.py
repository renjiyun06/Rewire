"""Run with python3 -B server/test-web-users.py --shared-files [--shared-browser]."""
import json
import secrets
import uuid
from urllib.parse import quote


def check(request, login, origin, evaluate, home):
    hot = "(Smalltalk compiler evaluate: (Smalltalk imageDirectory parent / 'server' / 'install-shared-files.st') contents)"
    assert evaluate(hot + " isEmpty") == "true"
    cookie = login("demo", "demo-pass")
    guest = login("viewer", "访客登录")
    evaluate("RwWebAccess compile: 'authorize: req secure: tls peer: ip server: srv ^ srv reply: nil status: 403'. "
             "RwInvocation removeSelector: #sharedFile:. RwInvocation removeSelector: #sharedFiles. "
             "RwWebAccess removeSelector: #sharedRequest:key:peer:server:. true")
    changed = evaluate(hot)
    assert all(name in changed for name in ("sharedFile:", "sharedFiles", "authorize:secure:peer:server:"))
    assert evaluate(hot + " isEmpty") == "true"
    headers = {"Origin": origin, "X-Rewire": "shared-files-v1", "Cookie": cookie}
    def command(op, status=200, **fields):
        raw = request("/", dict(op=op, **fields), headers, status)[1]
        return json.loads(raw) if raw else None

    def put(uid, offset, data, status=200):
        h = {**headers, "Content-Type": "application/octet-stream", "X-Rewire-File": uid,
             "X-Rewire-Offset": str(offset)}
        raw = request("/", data, h, status)[1]
        if status == 200:
            assert json.loads(raw)["offset"] == offset + len(data)

    for changes, status in [({"Cookie": ""}, 401), ({"Cookie": guest}, 403),
                            ({"Sec-Fetch-Site": "cross-site"}, 403), ({"Origin": "https://invalid.test"}, 403)]:
        request("/", dict(op="list"), {**headers, **changes}, status)
    assert evaluate("Rewire relay executionPeers: #('127.0.0.1') webChat: 'devices'") == "true"
    request("/", dict(op="list"), {**headers, "X-Real-IP": "127.0.0.2"}, 403)
    assert evaluate("Rewire relay executionPeers: #('127.0.0.1') webChat: 'lan'") == "true"
    state = command("list")
    assert state["files"] == [] and state["used"] == 0
    sample = "报告 #1 + %.zip"
    for bad in ["", "..", "../evil", "a\\b", "evil\nheader"]:
        command("begin", 400, name=bad, size=1)
    command("begin", 413, name=sample, size=state["maxFile"]+1)
    command("delete", 400, id="../web")
    reserved = [command("begin", name=sample, size=state["maxFile"])["id"]
                for _ in range(state["capacity"] // state["maxFile"])]
    command("begin", 507, name=sample, size=1)
    for uid in reserved:
        command("cancel", 204, id=uid)
    stale = command("begin",name=sample,size=32)["id"]
    assert evaluate(f"((RwSharedFiles current instVarNamed: 'uploads') at: '{stale}') at: 'touched' put: 0. true") == "true"
    put(stale, 0, b"expired", 404)
    data = bytes(range(256)) * 37000 + b"end"
    init = command("begin", name=sample, size=len(data))
    uid, chunk = init["id"], init["chunk"]
    put(uid, 1, b"gap", 409)
    put(uid, 0, data[:chunk])
    put(uid, 0, data[:chunk])
    put(uid, 0, b"x"*chunk, 409)
    command("finish", 409, id=uid)
    assert not command("list")["files"]
    path = "/?shared-file=" + uid
    request(path, headers={"Cookie":cookie}, status=404)
    for pos in range(chunk, len(data), chunk):
        put(uid, pos, data[pos:pos+chunk])
    put(uid, len(data), b"x", 413)
    item = command("finish", id=uid)
    assert item == command("finish", id=uid)
    duplicate = command("begin", name=sample, size=0)["id"]
    command("finish", id=duplicate)
    assert request("/?shared-file=" + duplicate, headers={"Cookie":cookie})[1] == b""
    assert duplicate != uid and len(command("list")["files"]) == 2
    command("delete", 204, id=duplicate)
    assert evaluate("RwSharedFiles removeProperty: #current. true") == "true"
    state = command("list")
    assert state["files"] == [item] and state["used"] == len(data)
    assert (home/"workbench"/"shared-files"/uid/"data").read_bytes() == data
    request(path, status=401)
    request(path, headers={"Cookie":guest}, status=403)
    h, raw = request(path, headers={"Cookie":cookie})
    assert raw == data and h["Cache-Control"] == "no-store"
    assert quote(sample).lower() in h["Content-Disposition"].lower(), h
    print("PASS owner, origin, device policy, reservations, offsets, retries, duplicate names, restart and binary stream", flush=True)

    # Fill a second page. Keep both an unfinished upload and a duplicate name.
    payloads = {uid: data}
    for i in range(34):
        name = sample if i == 0 else f"资料 {i} '🏠 " + "文" * 240 + ".txt"
        payload = f"file {i}".encode()
        key = command("begin", name=name, size=len(payload))["id"]
        put(key, 0, payload)
        command("finish", id=key)
        payloads[key] = payload
    pending = command("begin", name=sample, size=1)["id"]
    expected = {f["id"]: f for f in command("list")["files"]}
    assert payloads.keys() == expected.keys()

    def session(address, mixed):
        identity = dict(agent="Files"+str(address), instance=secrets.token_hex(16))
        def agent(op, **kw):
            return json.loads(request("/agent", dict(identity, op=op, **kw), secure=False, peer=address)[1])
        assert agent("hello", machine=secrets.token_hex(32), ready=True, version="0.40.0",
                     executionVersion=1, sessionControl=1, protocol="object-v1",
                     models=[dict(id="gpt-6.3-astra", efforts=["high"], fast=True)])["ok"]
        view = agent("browse")["view"]
        text = "把共享区里的文件全部取回来" if mixed else "请列出共享文件，先取 rwfile:" + uid
        msg = dict(request=str(uuid.uuid4()), binding=view["binding"], text=text)
        if mixed:
            msg["parts"] = [dict(kind="text", text=text), dict(kind="file", name="note.txt", data="YWJj")]
        assert agent("browse", id=view["id"], message=msg)["ok"]
        lease = agent("take")
        token = dict(id=lease["call"]["id"], lease=lease["lease"])
        call = f"(Rewire call: '{token['id']}')"
        def error(expr):
            return evaluate(f"[{call} {expr}] on: Error do: [:e | e messageText]")
        for expr in ("sharedFiles", f"sharedFile: '{uid}'"):
            assert error(expr) == "仅限执行中的聊天会话访问共享文件。"
        assert agent("started", **token, thread=secrets.token_hex(16), turn="transfer")["ok"]
        assert "call sharedFiles" in evaluate(call + " caller method sourceCode")
        for key in (duplicate, pending):
            assert error(f"sharedFile: '{key}'") == "共享文件不存在或已删除。"
        assert error("sharedFilesAfter: 'bad'") == "共享文件分页编号无效。"

        def listing(query=None):
            found = {}
            cursor = "nil"
            while True:
                expr = ("sharedFiles" if not found else f"sharedFilesAfter: {cursor}") if query is None else (
                    f"sharedFilesMatching: '{query}' after: {cursor}")
                page = json.loads(evaluate(f"{call} {expr}"))
                assert len(page["files"]) <= 32
                for row in page["files"]:
                    key = row["id"]
                    assert key not in found and row == expected[key]
                    found[key] = row
                if page["next"] is None:
                    assert len(found) == page["total"]
                    return found
                assert page["next"] == page["files"][-1]["id"]
                cursor = f"'{page['next']}'"

        files = listing()
        assert files == expected
        assert listing("报告 #1 + %.ZIP") == {k:v for k,v in expected.items() if v["name"] == sample}
        assert len(listing("资料")) == 33
        assert listing("不存在") == {}
        def ticket(key=uid):
            result = json.loads(evaluate(f"{call} sharedFile: '{key}'"))
            assert result["name"] == files[key]["name"] and result["size"] == len(payloads[key])
            assert result["url"] == origin+"/" and result["body"]["id"] == key
            return result
        def pickup(info, status=200, **extra):
            return request("/", info["body"], {**info["headers"], "X-Real-IP":f"127.0.0.{address}", **extra}, status)[1]
        for key in files:
            assert pickup(ticket(key)) == payloads[key]
        first = ticket()
        info = ticket()
        pickup(first, 403)
        pickup(info, 403, Origin=origin)
        pickup(info, 403, **{"X-Real-IP":"127.0.0.1"})
        assert pickup(info) == data
        pickup(info, 403)
        stale = ticket()
        assert evaluate(f"((((Rewire relay instVarNamed: 'jobs') detect: [:j | (j at: #call) id = '{token['id']}']) "
                        f"at: #sharedTickets) at: '{uid}') at: 2 put: 0. true") == "true"
        pickup(stale, 403)
        last = ticket()
        assert evaluate(call + " return: 'ok'") == "true"
        assert agent("done", **token)["ok"]
        pickup(last, 403)
        assert agent("leave")["ok"]
    session(3, False)
    session(4, True)
    command("cancel", 204, id=pending)
    for key in payloads:
        command("delete", 204, id=key)
    assert not command("list")["files"]
    request(path, headers={"Cookie":cookie}, status=404)
    assert not list((home/"workbench"/"shared-files").iterdir())
    print("PASS two hosts list, search and fetch all 35 files with and without references, peer, one-time use, completed call, deletion", flush=True)

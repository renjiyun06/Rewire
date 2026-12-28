"""Exercise reply file uploads, history and resource isolation in a disposable image."""
import base64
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
    name, instance, machine = "ReplyTest", secrets.token_hex(16), secrets.token_hex(32)

    def agent(op, status=200, **args):
        return request("/agent", dict(agent=name, instance=instance, op=op, **args), status=status)

    def register(**capabilities):
        assert agent("hello", machine=machine, version="0.33.0", protocol="object-v1",
                     executionVersion=1, sessionControl=1, ready=True, **capabilities,
                     models=[dict(id="gpt-6.3-astra", efforts=["low", "high"], fast=True)])["ok"]

    register(replyFilesVersion=1, publicationRoot="/work/rewire-out/")
    other = agent("browse")["view"]["id"]
    sid = agent("browse", create="files")["view"]["id"]

    def web(body=None, status=200, key=sid, peer=1):
        return request("/node/sessions", body, {"X-Rewire": "node-sessions",
                       "X-Rewire-View": "chat-controls-v1", "X-Rewire-Session": key,
                       "Origin": f"http://127.0.0.1:{port}"}, status, peer)

    binding = web()["view"]["binding"]
    assert web(dict(binding=binding, request=secrets.token_hex(16), text="请发图片和文件"))["view"]["pending"]
    lease = agent("take")
    token = dict(id=lease["call"]["id"], lease=lease["lease"])
    assert agent("started", **token, thread=secrets.token_hex(16), turn="test")["ok"]
    call = f"| call | call := Rewire call: '{token['id']}'. "
    assert evaluate(call + "call publicationDirectory") == f"/work/rewire-out/{token['id']}/"
    assert evaluate(call + "[call publishFile: call publicationDirectory, '../a'] on: Error do: [:e | 'denied']") == "denied"

    def pub(expr):
        return json.loads(evaluate(call + "STONJSON toString: (call " + expr + ")"))

    def stage(name):
        receipt = pub(f"publishFile: call publicationDirectory, '{name}'")
        assert receipt["state"] == "pending", receipt
        return receipt["key"]

    def check(key):
        return pub(f"publication: '{key}'")

    def upload(key, data, preview=b""):
        assert agent("beat", **token)["publication"]["key"] == key
        full = preview + data
        for offset in range(0, len(full), 196608):
            chunk = full[offset:offset + 196608]
            packet = dict(key=key, data=base64.b64encode(chunk).decode(), offset=offset, size=len(data),
                          previewSize=len(preview), mime="image/png" if preview else "application/octet-stream")
            assert not agent("reply-block", **dict(token, lease="stale"), **packet)["ok"]
            for _ in range(2):
                ack = agent("reply-block", **token, **packet)
                assert ack.get("next") == offset + len(chunk), ack
            if offset + len(chunk) < len(full):
                assert check(key)["state"] == "pending"
        ready = check(key)
        assert ready["state"] == "ready" and ready["size"] == len(data), ready
        return ready["markdown"]

    png = (Path(__file__).resolve().parents[1] / "client/assets/tray-dark-32.png").read_bytes()
    data = bytes(range(256)) * 1900
    picture = stage("首页.png")
    assert picture == stage("首页.png")
    file = stage("示例.bin")
    image_md = upload(picture, png, png)
    file_md = upload(file, data)
    assert image_md.startswith("![首页.png]") and file_md.startswith("[示例.bin]")
    assert not agent("media", id=sid, asset=picture)["ok"]
    skipped = stage("skip.txt")
    upload(skipped, b"no")
    failed = stage("missing.txt")
    assert agent("reply-block", **token, key=failed, error="file-unavailable")["ok"]
    assert check(failed)["state"] == "failed"
    assert "publication" not in agent("beat", **token)
    answer = f"这是预览。\n\n{image_md}\n\n附件 {file_md}\n\n![未授权](rewire://asset/{skipped})"
    # Never commit a file that is absent from the answer.
    answer = answer.replace(skipped, secrets.token_hex(16)) + "\n\n![外部图片](https://example.invalid/tracker.png)"
    assert evaluate(call + f"call return: '{answer}'") == "true"
    assert agent("done", **token)["ok"]
    turn = agent("browse", id=sid)["view"]["turns"][-1]
    assert turn == web()["view"]["turns"][-1] and turn["answer"] == answer
    assert [f["id"] for f in turn["replyFiles"]] == [picture, file]
    assert "/work/" not in json.dumps(turn)
    assert not agent("media", id=sid, asset=skipped)["ok"]
    for key, expected in [(picture, png), (picture+"-thumb", png), (file, data)]:
        assert not agent("media", id=other, asset=key)["ok"]
        assert base64.b64decode(agent("media", id=sid, asset=key)["data"]) == expected
        packet = dict(op="web-media", asset=key, offset=0, binding=binding)
        web(packet, 403, peer=2)
        assert not web(dict(packet, binding=web(key=other)["view"]["binding"]), 409, other)["ok"]
        result = b""
        while len(result) < len(expected):
            block = web(dict(packet, offset=len(result)))
            assert block["offset"] == len(result) and block["size"] == len(expected)
            result += base64.b64decode(block["data"])
        assert result == expected
    print("PASS reply files, mixed chunks, replay, missing files, history and session access", flush=True)
    assert web(dict(binding=binding, request=secrets.token_hex(16), text="取消测试"))["view"]["pending"]
    lease = agent("take")
    token = dict(id=lease["call"]["id"], lease=lease["lease"])
    assert agent("started", **token, thread=lease["call"]["thread"], turn="cancel")["ok"]
    call = f"| call | call := Rewire call: '{token['id']}'. "
    key = stage("未发送.png")
    assert not agent("reply-block", **token, key=key, data="YQ==", offset=0, size=8388609,
                     previewSize=0, mime="application/octet-stream")["ok"]
    assert evaluate(call + f"[call return: '[wait](rewire://asset/{key})'] on: Error do: [:e | 'pending']") == "pending"
    upload(key, png, png)
    view = agent("browse", id=sid)["view"]
    receipt = agent("cancel-call", id=sid, binding=view["binding"],
                    controlVersion=view["control"]["version"], callId=token["id"])
    assert receipt["view"]["turns"][-1]["state"] == "cancelled"
    assert not agent("reply-block", **token, key=key, error="file-unavailable")["ok"]
    assert not agent("fail", **token, text="interrupted")["ok"]
    assert not agent("media", id=sid, asset=key)["ok"]
    assert evaluate("(Smalltalk imageDirectory / 'reply-files') files size") == "2"
    assert agent("leave")["ok"]
    offline = web()["view"]
    assert offline["turns"][0]["replyFiles"] == turn["replyFiles"]
    packet = dict(op="web-media", asset=picture, offset=0, binding=offline["binding"])
    assert base64.b64decode(web(packet)["data"]) == png
    register()
    view = web()["view"]
    assert web(dict(binding=view["binding"], request=secrets.token_hex(16), text="兼容测试"))["view"]["pending"]
    lease = agent("take")
    token = dict(id=lease["call"]["id"], lease=lease["lease"])
    assert agent("started", **token, thread=lease["call"]["thread"], turn="legacy")["ok"]
    call = f"| call | call := Rewire call: '{token['id']}'. "
    assert "0.33.0" in evaluate(call + "[call publicationDirectory] on: Error do: [:e | e messageText]")
    assert evaluate(call + "call return: '仅文字'") == "true"
    assert agent("done", **token)["ok"]
    print("PASS limits, pending return, cancellation, offline reads and older agents", flush=True)
    if "--browser" in sys.argv:
        subprocess.run(["node", str(Path(__file__).with_name("test-web-reply-files.cjs")), str(port), sid], check=True)


if __name__ == "__main__":
    harness["main"](run)

"""Run on Ubuntu with python3 test-image-storage.py ~/Rewire.
Check in-memory operation and restart on an isolated image. No real agent or model is called.
Pass --test-snapshot to save and restart only the disposable copy at the end.
"""
import base64
import json
import os
from pathlib import Path
import secrets
import shutil
import socket
import sys
import tempfile
import subprocess
import time
from urllib.request import build_opener, ProxyHandler, Request
from concurrent.futures import ThreadPoolExecutor

source = Path(sys.argv[1]).expanduser().resolve()
vm = source / "vm" / "pharo"
# The only listener allowed in the disposable image is on the loopback interface.
for port in (47667, 47669):
    with socket.socket() as sock:
        sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        sock.bind(("127.0.0.1", port))
        sock.listen()
tmpdir = tempfile.TemporaryDirectory(prefix="rewire-test-")
base = Path(tmpdir.name)
home = base / "sandbox"
work = home / "workbench"
image = work / "Rewire.image"
work.mkdir(parents=True, mode=0o700)
src = source / "workbench"
for old in [src/"Rewire.image", src/"Rewire.changes", *src.glob("*.sources")]:
    shutil.copyfile(old, work / old.name)
if image.samefile(src / "Rewire.image") or image.stat().st_nlink != 1:
    raise RuntimeError("Refusing to run outside an independent sandbox image")
tls = home / "nginx" / "tls"
tls.mkdir(mode=0o700, parents=True)
(tls / "relay.key").write_text(secrets.token_hex(32))
bootstrap = base / "bootstrap.st"
bootstrap.write_text("""
(Smalltalk imageDirectory parent basename = 'sandbox' and: [
    RwMcpServer status = 'Rewire MCP stopped' ]) ifFalse: [ self error: 'Isolated images only' ].
RwMcpServer class compile: 'bindingAddress ^ #[127 0 0 1]'.
RwMcpServer class compile: 'port ^ 47667'.
Rewire classPool at: #Sessions put: Dictionary new.
Rewire classPool at: #Client put: RwRelay new.
Rewire relay executionPeers: #('127.0.0.1') webChat: 'devices'.
""", encoding="utf8")
# Pharo prepares the private fixture. Ordinary service operations must not write it.
subprocess.run([str(vm),"--headless",str(image),"st","--save","--quit",str(bootstrap)],
               cwd=work, check=True, timeout=25, env=dict(os.environ, REWIRE_HOME=str(home)))
url = "http://127.0.0.1:47667"
http = build_opener(ProxyHandler({}))
machine = secrets.token_hex(32)
model = "gpt-6.3-astra"
name = "test_image_node"
instance = None
server = None

def api(path, data=None):
    req = Request(url+path, None if data is None else json.dumps(data).encode(), {"Content-Type": "application/json"})
    with http.open(req, timeout=10) as res:
        return json.load(res)

def agent(op, **kw):
    return api("/agent", dict(op=op, agent=name, instance=instance, **kw))

def evaluate(code):
    r = api("/mcp", dict(jsonrpc="2.0", method="tools/call", id=1,
        params=dict(name="rewire_eval", arguments=dict(code=code))))["result"]
    t = r["content"][0]["text"]
    assert not r["isError"], t[:320]
    return t

def start():
    global instance, server
    instance = secrets.token_hex(16)
    server = subprocess.Popen([str(vm), "--headless", str(image), "eval", "--keepAlive",
        "(RwMcpServer port = 47667 and:[RwMcpServer bindingAddress = #[127 0 0 1]]) ifFalse:[self error:'sandbox only']. Rewire start"],
        cwd=work, env=dict(os.environ, REWIRE_HOME=str(home)))
    for i in range(100):
        assert server.poll() is None, "startup failed"
        try:
            if api("/health")["status"] == "ok":
                break
        except OSError:
            time.sleep(.05)
    else:
        raise RuntimeError("startup timeout")
    assert evaluate("Rewire respondsTo: #save") == "false"
    assert evaluate("Smalltalk globals includesKey: #RwImageStore") == "false"
    assert evaluate("Smalltalk respondsTo: #snapshot:andQuit:") == "true"
    assert evaluate("{(Rewire status at:'pending') size. (Rewire status at:'online') size. Rewire relay webChatScope. (Rewire relay executionPeers size)}") == "#(0 0 'devices' 1)"
    assert agent("hello", machine=machine, protocol="object-v1", ready=True, version="0.9.8",
        executionVersion=1, models=[dict(id=model, efforts=["low","high"], fast=True)])["ok"]
    assert evaluate("(Rewire relay instVarNamed:'watchdog') isTerminated not") == "true"
    assert evaluate("(RwMcpServer propertyAt:#chatHttps) isListening") == "true"
    print("start OK", image.stat().st_size, flush=True)

def stop():
    if server and server.poll() is None:
        server.kill()
        server.wait(timeout=5)

def read():
    return agent("browse",id=sid)["view"]

def web_session(edit=None):
    headers = {"Content-Type": "application/json", "X-Rewire": "node-sessions",
               "X-Rewire-Session": sid, "Origin": url}
    request = Request(url + "/node/sessions", None if edit is None else json.dumps(edit).encode(), headers)
    with http.open(request, timeout=10) as response:
        return json.load(response)

def selected(page):
    return next(s for g in page["groups"] for s in g["sessions"] if s["id"] == sid)

def post(nonce, question):
    return agent("browse",id=sid,message=dict(text=question,request=nonce,binding=read()["binding"]))

def take(thread):
    taken = agent("take")
    call = taken["call"]
    assert call
    token = dict(id=call["id"], lease=taken["lease"])
    assert agent("started",**token,thread=thread,turn=secrets.token_hex(16))["ok"]
    return token

def image_version():
    info = image.stat()
    return info.st_ino, info.st_mtime_ns, info.st_size

try:
    initial = image_version()
    start()
    sid = agent("browse",create="image_test")["view"]["id"]
    original = read()
    first = selected(web_session())
    assert (first["name"], first["key"], first["icon"], first["appearanceVersion"]) == ("image_test", "image_test", "chat", 0)
    edited = web_session(dict(op="appearance", binding=original["binding"], appearanceVersion=0,
                              name="  计划 · 01  ", icon="book"))
    assert edited["view"]["revision"] == original["revision"]
    desktop = agent("browse", create="image_test")
    assert desktop["view"]["id"] == sid and selected(desktop) == selected(edited)
    assert selected(desktop)["name"] == "计划 · 01" and selected(desktop)["icon"] == "book"
    update = dict(id=sid, binding=original["binding"], appearanceVersion=1, name="计划和审核", icon="code")
    assert agent("appearance", **update)["ok"]
    assert agent("appearance", **update)["reason"] == "stale-appearance"
    after = web_session()
    assert selected(after)["name"] == "计划和审核" and selected(after)["icon"] == "code"
    assert selected(after)["appearanceVersion"] == 2 and after["view"]["turns"] == []
    assert read() == original and image_version() == initial
    print("PASS web and desktop appearance over HTTP, stable history, version guard, no disk writes")
    assert evaluate("Rewire route:#testimage toNode: (Rewire nodeForAgent:'test_image_node'). true") == "true"
    assert evaluate("Rewire relay executionPeers: #('127.0.0.1') webChat: 'lan'. Rewire relay webChatScope") == "lan"
    assert evaluate("Rewire relay executionPeers: #('127.0.0.1') webChat: 'devices'") == "true"
    assert evaluate("(Rewire session: #testimage) askAsync: 'program test'. true") == "true"
    program = take(secrets.token_hex(16))
    assert evaluate("(Rewire call:'"+program['id']+"') return:'ok'. true") == "true"
    assert agent("done", **program)["ok"]
    for i in range(3):
        assert read()["revision"] == original["revision"]
    assert image_version() == initial
    settings = dict(model=model,effort="low",fast=True)
    assert agent("configure", id=sid, binding=original["binding"], serial=0, settings=settings)["ok"]
    raw_text = "  你好，镜像\n\n下一行  \n"
    assert not post(secrets.token_hex(16), "  \n ")["ok"]
    nonce = secrets.token_hex(16)
    with ThreadPoolExecutor(max_workers=3) as pool:
        requests = [pool.submit(post, nonce, raw_text) for _ in range(3)]
        assert all(x.result()["ok"] for x in requests)
    assert len(read()["turns"]) == 1
    lease = take(secrets.token_hex(16))
    assert evaluate("(Rewire call:'"+lease['id']+"') return:'已收到'. true") == "true"
    assert agent("done",**lease)["ok"]
    before = read()
    assert before["stored"] and before["canStartContext"]
    assert before["revision"] != original["revision"] and before["execution"]["current"] == settings
    assert before["turns"][0]["answer"]=="已收到"
    assert before["turns"][0]["question"]==raw_text
    assert image_version() == initial
    print("PASS registration, access, routes, program calls, settings, chat and result in memory")
    assert post(nonce,raw_text)["ok"] and len(read()["turns"])==1
    assert agent("new-context", id=sid, binding=before["binding"], revision=before["revision"])["ok"]
    v = read()
    assert v["turns"][-1]["contextAfter"] and not v["canStartContext"]
    assert v["binding"] != before["binding"] and v["execution"] == before["execution"]
    assert agent("new-context", id=sid, binding=before["binding"],
                 revision=before["revision"])["reason"] == "reconnected"
    assert post(secrets.token_hex(16),"请求执行中断")["ok"]
    lease = take(secrets.token_hex(16))
    assert read()["pending"] and len(read()["turns"]) == 2
    time.sleep(1.3)  # Let the expiry watchdog run.
    assert image_version() == initial
    print("PASS context change, stale binding, deduplication and no background image writes")
    stop()
    start()
    assert not agent("beat",**lease)["ok"]
    assert agent("browse", id=sid)["view"] is None
    assert evaluate("(Rewire status at:'routes') includesKey:#testimage") == "false"
    fresh = agent("browse", create="image_test")["view"]
    assert selected(web_session()) == first
    assert fresh["id"] == sid and fresh["turns"] == [] and not fresh["pending"]
    assert fresh["execution"]["serial"] == 0 and not fresh["canStartContext"]
    assert image_version() == initial and not (home / "node-data").exists()
    print("PASS restart loads the original image, drops runtime state and rejects old leases")

    # Exercise Zinc's real request size gate, not just RwRelay>>handle:from:.
    def upload_file(data):
        attachment = dict(kind="file", name="test.bin", data=base64.b64encode(data).decode())
        msg = dict(binding=fresh["binding"], request=secrets.token_hex(16), text="", parts=[attachment])
        return agent("browse", id=sid, message=msg)

    blob = b"01234567" * 1048576
    assert upload_file(blob+b"x")["reason"] == "invalid-attachment"
    assert not read()["turns"]
    packet = upload_file(blob)
    turn = packet["view"]["turns"][-1]
    assert "_blobs" not in turn and "data" not in turn["parts"][0]
    ident = turn["parts"][0]["id"]
    assert base64.b64decode(agent("media", id=sid, asset=ident)["data"], validate=True) == blob
    desktop_thread = secrets.token_hex(16)
    lease = take(desktop_thread)
    assert evaluate("(Rewire call:'"+lease['id']+"') return:'ok'. true") == "true"
    assert agent("done", **lease)["ok"]
    assert image_version() == initial
    print("PASS 8 MiB file limit, single message, isolated metadata and binary round trip")

    # Disposable VM only. Stub the actual provider in this image.
    assert evaluate("RwRelay compile: 'transcribe: blob while: active ^ ''语音验证''' classified:'speech'. true") == "true"
    import struct
    pcm = b'\x10\x02' * (300*16000)
    header = struct.pack('<4sI4s4sIHHIIHH4sI',b'RIFF',len(pcm)+36,b'WAVE',b'fmt ',16,1,1,16000,32000,2,16,b'data',len(pcm))
    audio=header+pcm
    request=secrets.token_hex(16)
    context=read()['binding']
    def postpiece(pos):
        block=audio[pos:pos+786432]
        return agent("voice-block",id=sid,request=request,binding=context,size=len(audio),position=2,offset=pos,data=base64.b64encode(block).decode())
    assert not postpiece(786432)["ok"]
    for pos in range(0,len(audio),786432):
        ack=postpiece(pos)
        assert ack.get("next")==min(pos+786432,len(audio)), ack
    parts=[dict(kind="file",name="large.bin",data=base64.b64encode(blob).decode()),dict(kind="voice",name="voice.wav",upload=True,size=len(audio))]
    msg=dict(request=request,binding=context,text="",parts=parts)
    for _ in range(2):
        res=agent("browse",id=sid,message=msg)
        assert res["ok"],str(res)[:170]
    turns=res["view"]["turns"]
    assert len(turns)==2
    turn=turns[-1]
    assert "_blobs" not in turn and turn["parts"][1]["millis"]==300000
    asset=turn["parts"][1]["id"]
    for pos in range(0,len(audio),786432):
        r=agent("media",id=sid,asset=asset,offset=pos)
        assert r["size"]==len(audio) and r["offset"]==pos
        assert base64.b64decode(r["data"],validate=True)==audio[pos:pos+786432]
    print("PASS real Zinc transport: full 8 MiB ordinary file plus 5 minute 16 kHz recording, deduplication, exact playback")

    lease = take(desktop_thread)
    c = "(Rewire call:'"+lease["id"]+"')"
    assert evaluate(c+" message selector asString = 'replyTo:'") == "true"
    assert evaluate(c+" caller method selector = #answerMixed:using:") == "true"
    for phrase in ("原始转录", "专有名词", "kind=voice", "本轮直接处理"):
        assert evaluate(c+" caller method sourceCode includesSubstring:'"+phrase+"'") == "true"
    assert evaluate("((STONJSON fromString:"+c+" message arguments first) second at:'transcript')='语音验证'") == "true"
    assert evaluate("("+c+" message arguments first includesSubstring:'corrected') not") == "true"
    assert evaluate("("+c+" attachmentAt:1) size=8388608") == "true"
    active_view = read()
    assert "语音验证" not in json.dumps(active_view, ensure_ascii=False)
    assert active_view["turns"][-1]["question"] == "【附件 · large.bin】【语音】"
    assert "transcript" not in active_view["turns"][-1]["parts"][1]
    assert evaluate(c+" return:'直接答复'. true") == "true"
    assert agent("done",**lease)["ok"]
    turns=read()["turns"]
    assert len(turns)==2 and turns[-1]["answer"]=="直接答复"
    assert "语音验证" not in json.dumps(turns, ensure_ascii=False)
    print("PASS displayed history and pending summary omit speech text, model still has raw transcript")
    # Same voice-only message through the original inline client and new
    # staged path. A lost final acknowledgement must never start a second call.
    samples = pcm[:66*32000]
    note = struct.pack('<4sI4s4sIHHIIHH4sI', b'RIFF', len(samples)+36, b'WAVE', b'fmt ',
                       16, 1, 1, 16000, 32000, 2, 16, b'data', len(samples)) + samples
    for staged in (False, True):
        req_id = secrets.token_hex(16)
        part = dict(kind="voice", name="voice.wav")
        before = len(read()["turns"])
        if staged:
            for pos in range(0, len(note), 786432):
                block = note[pos:pos+786432]
                ack = agent("voice-block", id=sid, request=req_id, binding=context, size=len(note),
                            position=1, offset=pos, data=base64.b64encode(block).decode())
                assert ack["next"] == pos+len(block)
            assert len(read()["turns"]) == before
            part.update(upload=True, size=len(note))
        else:
            part["data"] = base64.b64encode(note).decode()
        packet = dict(request=req_id, binding=context, text="", parts=[part])
        for _ in range(2):
            res = agent("browse", id=sid, message=packet, revision="", includeLocalThread=True)
            assert res["ok"] and len(res["view"]["turns"]) == before+1
        last = res["view"]["turns"][-1]
        assert last["question"] == "【语音】" and last["parts"][0]["millis"] == 66000
        assert base64.b64decode(agent("media", id=sid, asset=last["parts"][0]["id"])["data"]) == note
        lease = take(desktop_thread)
        assert evaluate("(Rewire call:'"+lease["id"]+"') return:'ok'. true") == "true"
        assert agent("done", **lease)["ok"]
    print("PASS 66s voice alone, inline and staged upload, identical playback, duplicate submit only once")
    assert not agent("take").get("call")
    assert image_version() == initial
    print("PASS rewire_eval caller guidance, original transcript, one reply without correction, empty queue")

    # Only exercise an explicit save on the disposable VM after the in-memory
    # checks. Cold startup discards MCP workers, so the process that completes
    # Pharo's deferred startup actions must be independent of those workers.
    if "--test-snapshot" in sys.argv[2:]:
        if image.samefile(src / "Rewire.image") or image.stat().st_nlink != 1 or image.resolve().parent != base.resolve() / "sandbox/workbench":
            raise RuntimeError("Expected an isolated snapshot target")
        assert post(secrets.token_hex(16), "snapshot fixture")["ok"]
        saving = take(desktop_thread)
        path = str(image.resolve()).replace("'", "''")
        code = f"""(Smalltalk imagePath = '{path}' and: [RwMcpServer port = 47667
                 and: [RwMcpServer bindingAddress = #[127 0 0 1]]])
            ifFalse: [self error: 'Isolated fixture only'].
        [ (Smalltalk snapshot: true andQuit: false) isImageStarting
              ifFalse: [Smalltalk globals at: #RwFixtureSaveDone put: true] ]
            forkAt: Processor userSchedulingPriority named: 'Rewire test snapshot'.
        'scheduled'"""
        assert evaluate(code) == "scheduled"
        for _ in range(80):
            if evaluate("Smalltalk globals includesKey: #RwFixtureSaveDone") == "true":
                break
            time.sleep(.1)
        else:
            raise RuntimeError("Isolated snapshot did not finish")
        assert image_version() != initial and api("/health")["status"] == "ok"
        assert evaluate("(Rewire call:'"+saving["id"]+"') return:'saved'") == "true"
        assert agent("done", **saving)["ok"] and read()["turns"][-1]["answer"] == "saved"
        stop()
        start()
        restored = read()
        assert not restored["pending"] and restored["turns"][-2]["answer"] == "ok"
        assert restored["turns"][-1]["state"] == "failed"  # reply postdates the save
        assert post(secrets.token_hex(16), "after restore")["ok"]
        lease = take(desktop_thread)
        assert evaluate("(Rewire call:'"+lease["id"]+"') return:'ok'") == "true"
        assert agent("done", **lease)["ok"]
        print("PASS explicit snapshot, restart, interruption handling and next call on same thread")

finally:
    stop()
    tmpdir.cleanup()

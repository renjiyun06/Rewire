"""Exercise the real relay on loopback, with a disposable clean image and no model."""
from concurrent.futures import ThreadPoolExecutor
from http.client import HTTPConnection
import json
import os
from pathlib import Path
import secrets
import shutil
import socket
import subprocess
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]


def run(port):
    def request(host, path, body=None, status=200):
        conn = HTTPConnection("127.0.0.1", port, timeout=5,
                              source_address=(f"127.0.0.{host}", 0))
        try:
            conn.request("GET" if body is None else "POST", path,
                         None if body is None else json.dumps(body),
                         {"Content-Type": "application/json"})
            res = conn.getresponse()
            data = res.read()
            assert res.status == status, (res.status, data[:140])
            return json.loads(data)
        finally:
            conn.close()

    for _ in range(100):
        try:
            if request(1, "/health")["status"] == "ok":
                break
        except OSError:
            time.sleep(.05)
    else:
        raise RuntimeError("loopback startup timed out")

    def evaluate(code):
        r = request(1, "/mcp", dict(jsonrpc="2.0", method="tools/call", id=1,
                    params=dict(name="rewire_eval", arguments=dict(code=code))))["result"]
        assert not r["isError"], r
        return r["content"][0]["text"]

    def phone(body=None, host=2, status=200, session=None):
        conn = HTTPConnection("127.0.0.1", port, timeout=5, source_address=(f"127.0.0.{host}", 0))
        try:
            headers = {"X-Rewire": "node-sessions", "X-Rewire-View": "chat-controls-v1",
                       "X-Rewire-Session": session or sid, "Content-Type": "application/json",
                       "Origin": f"http://127.0.0.1:{port}", "Sec-Fetch-Site": "same-origin"}
            conn.request("POST" if body else "GET", "/node/sessions",
                         json.dumps(body) if body else None, headers)
            response = conn.getresponse()
            raw = response.read()
            assert response.status == status, (response.status, raw[:100])
            if status != 403:
                assert response.getheader("Cache-Control") == "no-store"
                return json.loads(raw)
        finally:
            conn.close()

    def register(host, legacy=False, ready=True, machine=None, version="0.23.0", pi=None):
        credentials = dict(agent="SameName", instance=secrets.token_hex(16))

        def send(op, status=200, **data):
            return request(host, "/agent", dict(credentials, op=op, **data), status=status)

        extra = {} if legacy else dict(activityVersion=1, hostVersion=1)
        if pi is not None:
            extra.update(executorVersion=1, piModels=pi)
        assert send("hello", machine=machine or secrets.token_hex(32), protocol="object-v1",
                    executionVersion=1, sessionControl=1, version="0.22.2" if legacy else version,
                    models=[dict(id="gpt-6.3-astra", efforts=["low", "high"], fast=True)] if ready else [],
                    ready=ready, **extra)["ok"]
        return send

    def group(page, owner):
        return next(g for g in page["groups"]
                    if any(s["main"] and s["id"] == owner for s in g["sessions"]))

    owner, first, second, old = register(2), register(3), register(4), register(5, True)
    sid = owner("browse", create="test")["view"]["id"]

    # A host has no dependency on the selection, a lease, or an active chat.
    main = owner("browse")["view"]["id"]
    legacy_id = old("browse")["view"]["id"]
    assert group(first("browse"), legacy_id)["agentVersion"] == "0.22.2"
    assert first("host-watch", id=legacy_id)["reason"] == "host-legacy"
    assert old("host-watch", id=main)["reason"] == "host-legacy"
    assert not first("host-watch", id=sid)["ok"]
    host = dict(os="linux", history=[[None, 62], [25, 63]],
                memory=[10, 16], swap=[0, 0], volumes=[["system", [24, 80]]],
                quota=dict(state="chatgpt", tag="ABCDE123", remaining=68,
                           reset=1999999999, updated=1799999999))

    def pending(n):
        for _ in range(90):
            if evaluate("((Rewire relay instVarNamed: 'online') values count: [:r | r includesKey: #hostWait])") == str(n):
                return
            time.sleep(.01)
        raise AssertionError("unexpected host subscription count")

    def web_pending(n):
        for _ in range(100):
            count = evaluate("((Rewire relay instVarNamed: 'online') values sum: [:r | (r at: #webHostWaits ifAbsent: [#()]) size])")
            if count == str(n):
                return
            time.sleep(.01)
        raise AssertionError("unexpected web host subscriptions")

    web_host = dict(op="web-host")
    assert evaluate("Rewire relay executionPeers: #('127.0.0.2') webChat: 'devices'") == "true"
    phone(web_host, host=8, status=403, session=main)
    assert phone(web_host, status=409)["reason"] == "host-offline"  # secondary session
    assert phone(dict(web_host, id=main), session=main, status=409)["reason"] == "invalid-request"
    assert phone(web_host, session=legacy_id, status=409) == dict(
        ok=False, reason="host-legacy", id=legacy_id, agentVersion="0.22.2")
    assert "agentVersion" not in group(phone(), main)
    assert evaluate("Rewire relay executionPeers: #() webChat: 'lan'") == "true"
    with ThreadPoolExecutor(max_workers=5) as pool:
        readers = [pool.submit(w, "host-watch", id=main) for w in [owner,first,second]]
        phones = [pool.submit(phone, web_host, ip, session=main) for ip in [2, 8]]
        pending(3)
        web_pending(2)
        owner("host-send", frame=host)  # no request issued yet
        web_pending(2)
        assert not first("host-watch", id=main)["ok"]
        directive = owner("take")
        assert directive == {"ok": True, "hostSample": True, "call": None}
        second("host-send", id=main, frame=host)
        pending(3)
        for bad in [dict(host, extra="email"),dict(host, memory=[30,10]),
                    dict(host,history=[[None, 101]]), dict(host,history=[[1,2]]*32),
                    dict(host,volumes=[["/private", [1,2]]]),
                    dict(host,quota=dict(host["quota"],tag="bad@user")),
                    dict(host,quota=dict(host["quota"],remaining=110))]:
            assert not owner("host-send", frame=bad)["ok"]
        assert owner("host-send", frame=host)["ok"]
        assert all(f.result()==dict(ok=True,id=main,frame=host) for f in readers)
        assert all(f.result()==dict(ok=True,id=main,agentVersion="0.23.0",frame=host) for f in phones)
        web_pending(0)
        pending(0)
        # No replay or expiry leak. Ignore unsolicited and delayed data.
        owner("host-send",frame=host)
        timed = pool.submit(phone, web_host, session=main, status=409)
        assert first("host-watch",id=main)["reason"]=="stale-host"
        assert timed.result()["reason"] == "stale-host"
        web_pending(0)
        pending(0)
        setup_machine = secrets.token_hex(32)
        setup = register(6, ready=False, machine=setup_machine)
        setup_id = setup("browse")["view"]["id"]
        setup_group = group(first("browse"), setup_id)
        assert setup_group["agentVersion"] == "0.23.0" and "createBinding" not in setup_group
        waiting = pool.submit(first, "host-watch", id=setup_id)
        mobile = pool.submit(phone, web_host, session=setup_id)
        pending(1)
        web_pending(1)
        assert setup("take") == {"ok": True, "hostSample": True, "call": None}
        unavailable = dict(host, quota=dict(state="unavailable", tag=None,
                                            remaining=None, reset=None, updated=None))
        assert setup("host-send", frame=unavailable)["ok"]
        assert waiting.result()["frame"] == unavailable
        assert mobile.result()["frame"] == unavailable
        revoked = pool.submit(phone, web_host, host=8, session=setup_id, status=409)
        web_pending(1)
        assert setup("take")["hostSample"]
        assert evaluate("Rewire relay executionPeers: #('127.0.0.2') webChat: 'devices'") == "true"
        assert setup("host-send", frame=host)["ok"]
        assert revoked.result() == dict(ok=False, reason="restricted")
        previous = pool.submit(phone, web_host, session=setup_id, status=409)
        web_pending(1)
        assert setup("take")["hostSample"]
        assert setup("leave")["ok"]
        assert phone(web_host, session=setup_id, status=409)["reason"] == "host-offline"
        assert first("host-watch", id=setup_id)["reason"] == "host-offline"
        assert evaluate("Rewire relay executionPeers: #() webChat: 'lan'") == "true"
        replacement = register(6, machine=setup_machine, version="0.23.5")
        current = pool.submit(phone, web_host, session=setup_id)
        web_pending(1)
        assert replacement("take")["hostSample"]
        assert replacement("host-send", frame=host)["ok"]
        assert current.result()["agentVersion"] == "0.23.5"
        assert previous.result()["reason"] == "stale-host"
        assert replacement("leave")["ok"]
    print("PASS phone host targets, privacy, shared reads, not-ready, expiry and access changes")
    print("PASS host charts, local/remote and concurrent viewers, privacy, legacy, no replay")

    def view(who=first):
        return who("browse", id=sid, includeLocalThread=True)["view"]

    def submit():
        assert first("browse", id=sid, message=dict(request=secrets.token_hex(16),
                     binding=view()["binding"], text="probe"))["ok"]

    thread = secrets.token_hex(16)

    def start(with_host=False):
        lease = owner("take")
        assert lease.get("hostSample", False) is with_host
        key = dict(id=lease["call"]["id"], lease=lease["lease"])
        turn = secrets.token_hex(16)
        assert owner("started", **key, thread=thread, turn=turn)["ok"]
        return key, turn

    submit()
    with ThreadPoolExecutor(max_workers=1) as pool:
        waiting = pool.submit(first, "host-watch", id=main)
        pending(1)
        key, turn = start(with_host=True)
        assert owner("host-send", frame=host)["ok"]
        assert waiting.result()["frame"] == host
    selected = view()
    stream = selected["activityStream"]
    assert stream != key["lease"] and key["lease"] not in json.dumps(selected)
    assert "activityStream" not in view(old) and "activityStream" not in view(owner)
    assert "localThreadId" not in selected and view(owner)["localThreadId"] == thread
    assert "activityAfter" not in owner("beat", **key)
    watch = dict(id=sid, binding=selected["binding"], call=key["id"], stream=stream, after=0)
    # The browser shares the producer's IP but cannot read a local thread.
    assert evaluate("Rewire relay executionPeers: #('127.0.0.2') webChat: 'devices'") == "true"
    browser = phone()["view"]
    assert browser["activityStream"] == stream and "localThreadId" not in browser
    assert browser["control"]["currentCall"]["canCancel"] and key["lease"] not in json.dumps(browser)
    restricted = phone(host=8)["view"]
    assert "activityStream" not in restricted and "canCancel" not in restricted["control"]["currentCall"]
    read = dict(op="web-activity", **{k: v for k, v in watch.items() if k != "id"})
    phone(read, host=8, status=403)
    for bad in [dict(id=main), dict(call="wrong"), dict(binding="old"), dict(stream="old"), dict(after=-1)]:
        assert not phone({**read, **bad}, status=409)["ok"]
    assert not owner("activity-watch", **watch)["ok"]
    for field in ("id", "binding", "call", "stream", "after"):
        assert not first("activity-watch", **dict(watch, **{field: "wrong"}))["ok"]
    assert not old("activity-watch", **watch)["ok"]
    frame = dict(after=0, total=2, elapsed=130,
                 rows=[[1, "edit", "done", "修改文件 main.rs", 2, 30],
                       [2, "tool", "running", "调用工具 rewire_eval", 90, None]])

    def demand(after=0):
        for _ in range(70):
            if owner("beat", **key).get("activityAfter") == after:
                return
            time.sleep(.01)
        raise AssertionError("missing watcher demand")

    with ThreadPoolExecutor(max_workers=3) as pool:
        web = pool.submit(phone, read)
        demand()
        assert phone()["view"]["activityStream"] == stream  # reader does not hold relay lock
        assert owner("activity-send", **key, frame=frame)["ok"]
        assert web.result() == dict(ok=True, stream=stream, frame=frame)
        assert "activityAfter" not in owner("beat", **key)
        assert evaluate("((Rewire relay instVarNamed: 'jobs') first includesKey: #webActivityWaits)") == "false"
        assert evaluate("Rewire relay executionPeers: #() webChat: 'lan'") == "true"
        web = pool.submit(phone, dict(read, after=1), 8)
        demand(1)
        one = pool.submit(first, "activity-watch", **watch)
        demand()
        assert not first("activity-watch", **watch)["ok"]
        assert not second("activity-send", **key, frame=frame)["ok"]
        assert not owner("activity-send", id=key["id"], lease="wrong", frame=frame)["ok"]
        for bad in (dict(frame, extra="private"), dict(frame, rows=frame["rows"] * 257),
                    dict(frame, rows=[[2, "note", "done", "private", 2, 30]])):
            assert not owner("activity-send", **key, frame=bad)["ok"]
        assert owner("activity-send", **key, frame=frame)["ok"]
        assert one.result() == dict(ok=True, stream=stream, frame=frame)
        assert web.result()["frame"] == frame
        assert "activityAfter" not in owner("beat", **key)
        one = pool.submit(first, "activity-watch", **dict(watch, after=1))
        demand(1)
        two = pool.submit(second, "activity-watch", **watch)
        demand()
        assert owner("activity-send", **key, frame=frame)["ok"]
        assert one.result()["frame"] == two.result()["frame"] == frame
        assert "activityAfter" not in owner("beat", **key)
        assert view() == selected
        assert evaluate("((Rewire relay instVarNamed: 'online') values anySatisfy: [:r | r includesKey: #activityWait])") == "false"
        assert evaluate("((Rewire relay instVarNamed: 'jobs') first includesKey: #frame)") == "false"
        print("PASS loopback lease/binding isolation, multiple viewers, summaries only, no history")
        assert not first("activity-watch", **watch)["ok"]  # timeout, no cached replay
        assert "activityAfter" not in owner("beat", **key)
        web = pool.submit(phone, read, 8, 409)
        demand()
        one = pool.submit(first, "activity-watch", **watch)
        assert first("pause", id=sid, binding=selected["binding"],
                     controlVersion=selected["control"]["version"])["ok"]
        assert owner("beat", **key)["pause"]
        assert not owner("activity-send", **key, frame=frame)["ok"]
        assert owner("paused", **key, thread=thread, turn=turn)["ok"]
        assert first("resume", id=sid, binding=selected["binding"],
                     controlVersion=view()["control"]["version"])["ok"]
        prior = key
        key, turn = start()
        assert key["id"] == prior["id"] and key["lease"] != prior["lease"]
        assert view()["activityStream"] != stream
        assert "activityAfter" not in owner("beat", **key)
        assert not owner("activity-send", **prior, frame=frame)["ok"]
        assert not one.result()["ok"]
        assert web.result()["reason"] == "stale-activity"
        assert phone(read, status=409)["reason"] == "stale-activity"
        assert phone()["view"]["activityStream"] == view()["activityStream"]
        print("PASS phone on producer IP and LAN, read-only limits, shared demand and stale streams")
        assert not first("activity-watch", **watch)["ok"]
        assert evaluate(f"(Rewire call: '{key['id']}') return: 'done'") == "true"
        assert not owner("activity-send", **key, frame=frame)["ok"]
        assert owner("done", **key)["ok"]
        assert "activityStream" not in view()
        assert view()["turns"][-1]["answer"] == "done"
        print("PASS no replay, pause/resume, stale packets, normal result and lease release")
        sid = old("browse")["view"]["id"]
        submit()
        lease = old("take")
        token = dict(id=lease["call"]["id"], lease=lease["lease"])
        assert old("started", **token, thread=secrets.token_hex(16), turn="legacy")["ok"]
        assert "activityStream" not in view()
        assert old("beat", **token) == {"ok": True}
        assert "activityStream" not in phone()["view"]
        assert evaluate(f"(Rewire call: '{token['id']}') return: 'normal'") == "true"
        assert old("done", **token)["ok"]
        print("PASS old executor and viewer fallback")

    # Cancellation targets the observed current call, never the next queued call.
    sid = owner("browse", create="cancel")["view"]["id"]
    thread = secrets.token_hex(16)

    def control_args(v):
        return dict(id=sid, binding=v["binding"], controlVersion=v["control"]["version"])

    def cancel_args(v):
        current = v["control"]["currentCall"]
        assert current["canCancel"]
        return dict(control_args(v), callId=current["id"])

    submit()
    assert not view()["control"]["currentCall"]
    key, turn = start()
    submit()
    selected = view()
    cancel = cancel_args(selected)
    queued = selected["control"]["waitingCalls"][0]
    assert "canCancel" not in queued and key["id"] == cancel["callId"]
    assert first("cancel-call", **control_args(selected))["reason"] == "invalid-request"
    for field, bad in (("binding", "old"), ("controlVersion", "old"), ("callId", queued["id"]),
                       ("id", main), ("extra", True)):
        assert not first("cancel-call", **dict(cancel, **{field: bad}))["ok"]
    assert owner("beat", **key)["ok"]
    stopped = first("cancel-call", **cancel)["view"]
    assert stopped["turns"][-2]["state"] == "cancelled", stopped["turns"]
    assert stopped["turns"][-1]["id"] == queued["id"] and not stopped["control"]["paused"]
    assert stopped["control"]["currentCall"]["state"] == "finishing"
    assert "canCancel" not in stopped["control"]["currentCall"]
    assert not owner("beat", **key)["ok"]
    assert not owner("fail", **key, text="interrupted")["ok"]
    key, turn = start()
    assert key["id"] == queued["id"]
    assert first("cancel-call", **cancel)["reason"] == "stale-call"
    cancel = cancel_args(view())
    assert evaluate(f"(Rewire call: '{key['id']}') return: 'result wins'") == "true"
    assert first("cancel-call", **cancel)["reason"] == "stale-call"
    assert owner("done", **key)["ok"] and view()["turns"][-1]["answer"] == "result wins"
    print("PASS current call only, stale clicks, next call and result winning the race")

    submit()
    key, turn = start()
    submit()
    cancel = cancel_args(phone()["view"])
    del cancel["id"]
    cancel["op"] = "cancel-call"
    for bad in [dict(id=main), dict(binding="old"), dict(controlVersion="old"), dict(callId="other")]:
        assert not phone({**cancel, **bad}, status=409)["ok"]
    assert owner("beat", **key)["ok"]
    stopped = phone(cancel, host=8)["view"]
    assert stopped["turns"][-2]["state"] == "cancelled" and "activityStream" not in stopped
    assert "canCancel" not in stopped["control"]["currentCall"]
    assert not owner("beat", **key)["ok"]
    assert not owner("fail", **key, text="interrupted")["ok"]
    key, turn = start()
    assert phone(cancel, status=409)["reason"] == "stale-call"
    assert evaluate(f"(Rewire call: '{key['id']}') return: 'kept'") == "true"
    assert owner("done", **key)["ok"]
    print("PASS phone cancellation ignores stale controls, duplicate clicks and the successor")

    submit()
    key, turn = start()
    submit()
    assert first("pause", **control_args(view()))["ok"] and owner("beat", **key)["pause"]
    assert owner("paused", **key, thread=thread, turn=turn)["ok"]
    paused = view()
    assert paused["control"]["currentCall"]["state"] == "suspended"
    stopped = owner("cancel-call", **cancel_args(paused))["view"]
    assert stopped["control"]["paused"] and stopped["control"]["currentCall"] is None
    assert stopped["turns"][-2]["state"] == "cancelled"
    assert first("resume", **control_args(stopped))["ok"]
    key, turn = start()
    assert key["id"] == stopped["control"]["waitingCalls"][0]["id"]
    assert evaluate(f"(Rewire call: '{key['id']}') return: 'next'") == "true"
    assert owner("done", **key)["ok"]
    print("PASS cancelling a suspended call keeps pause and the rest of the queue")

    assert evaluate(f"(Rewire sessionAt: '{sid}') askAsync: 'program'. true") == "true"
    key, turn = start()
    assert first("pause", **control_args(view()))["ok"] and owner("beat", **key)["pause"]
    assert first("cancel-call", **cancel_args(view()))["ok"]
    assert not owner("paused", **key, thread=thread, turn="wrong")["ok"]
    assert view()["control"]["busy"]
    assert not owner("paused", **key, thread=thread, turn=turn)["ok"]
    assert not view()["control"]["busy"] and view()["control"]["paused"]
    outcome = evaluate(f"| c | c := (Rewire sessionAt: '{sid}') lastCall. "
                       "{ c id. c state. [ c value ] on: Error do: [:e | e messageText] }")
    assert key["id"] in outcome and "#cancelled" in outcome and "Cancelled" in outcome, outcome
    assert first("resume", **control_args(view()))["ok"]
    print("PASS program receives cancellation and a late pause receipt releases the worker")

    # At the start of a continuation the call still holds the previous turn ID.
    submit()
    key, turn = start()
    assert first("pause", **control_args(view()))["ok"] and owner("beat", **key)["pause"]
    assert owner("paused", **key, thread=thread, turn=turn)["ok"]
    assert first("resume", **control_args(view()))["ok"]
    lease = owner("take")
    assert lease["resume"] and lease["call"]["id"] == key["id"]
    key = dict(id=key["id"], lease=lease["lease"])
    assert first("pause", **control_args(view()))["ok"] and owner("beat", **key)["pause"]
    assert first("cancel-call", **cancel_args(view()))["ok"]
    assert not owner("paused", **key, thread=thread, turn=turn)["ok"]
    assert view()["control"]["busy"]
    assert not owner("held", **key)["ok"]
    assert not view()["control"]["busy"] and view()["control"]["paused"]
    assert first("resume", **control_args(view()))["ok"]
    print("PASS cancellation before a resumed turn starts ignores the previous turn ID")

    # Registration and selection are independent, even for identically named hosts.
    machine = secrets.token_hex(32)
    remote = register(7, machine=machine, version="0.23.3")
    target = remote("browse")["view"]["id"]
    local = first("browse")["view"]["id"]

    page = first("browse", id=main)
    assert group(page, target)["agentVersion"] == "0.23.3"
    assert group(page, local)["agentVersion"] == "0.23.0"
    binding = group(page, target)["createBinding"]
    fields = dict(owner=target, binding=binding, name="会话 02", icon="compass")
    assert not first("create-session", owner=target, name="会话 02", icon="chat")["ok"]
    for bad in [dict(binding="stale"), dict(owner=main), dict(owner=local), dict(owner=sid),
                dict(message={"text": "never send"}), dict(id=main), dict(icon="invalid")]:
        assert not first("create-session", **{**fields, **bad})["ok"]
    result = first("create-session", **fields)
    assert result["ok"] and "localThreadId" not in result["view"] and not result["view"]["turns"]
    created = result["view"]["id"]
    assert group(result, target)["createBinding"] == binding
    for other in (local, main):
        assert group(result, other)["sessions"] == group(page, other)["sessions"]
    sessions = group(remote("browse"), target)["sessions"]
    assert len(sessions) == 2 and any(s["id"] == created and s["name"] == "会话 02"
                                   and s["icon"] == "compass" and not s["main"] for s in sessions)
    assert second("create-session", **fields)["reason"] == "session-exists"
    assert first("create-session", owner=local, name="会话 02", icon="chat")["ok"]
    assert remote("leave")["ok"]
    fields["name"] = "会话 03"
    offline = group(first("browse"), target)
    assert "createBinding" not in offline and "agentVersion" not in offline
    assert not first("create-session", **fields)["ok"]
    remote = register(7, machine=machine, version="0.23.4")
    assert group(first("browse"), target)["agentVersion"] == "0.23.4"
    assert first("create-session", **fields)["reason"] == "reconnected"
    assert len(group(remote("browse"), target)["sessions"]) == 2
    fields["binding"] = group(first("browse"), target)["createBinding"]
    with ThreadPoolExecutor(max_workers=2) as pool:
        replies = list(pool.map(lambda viewer: viewer("create-session", **fields), (first, second)))
    assert sum(r["ok"] for r in replies) == 1
    assert len(group(remote("browse"), target)["sessions"]) == 3
    assert evaluate("(Rewire relay instVarNamed: 'jobs') isEmpty") == "true"
    print("PASS desktop creation, equal names, same-name hosts, no messages, offline, reconnect and race")

    # A feature negotiation applies separately to the producer and viewer.
    pi_models = [dict(executor="pi", id=f"~vendor/chat-{n}:trial", efforts=["off", "high"], fast=False)
                 for n in range(403)]
    dual = register(10, version="0.24.0", pi=pi_models)
    ui = register(11, version="0.24.0", pi=[])
    sid = dual("browse")["view"]["id"]
    defaults = view(ui)["execution"]["current"]
    assert defaults == dict(model="gpt-6.3-astra", effort="high", fast=False)
    assert len(view(first)["execution"]["options"]) == 1
    assert len(view(ui)["execution"]["options"]) == 404
    choice = dict(executor="pi", model=pi_models[-1]["id"], effort="high", fast=False)

    def change(settings, current=None, who=ui, web=False, status=200):
        v = current or view(ui)
        opts = dict(binding=v["binding"], serial=v["execution"]["serial"], settings=settings)
        if web:
            return phone(dict(op="configure", **opts), host=10, session=sid)
        return who("configure", id=sid, status=status, **opts)

    def one_turn(settings, thread, next_settings):
        before = view(ui)
        assert dual("browse", id=sid, message=dict(request=secrets.token_hex(16),
                    binding=before["binding"], text="probe"))["ok"]
        assert change(next_settings)["reason"] == "busy"
        lease = dual("take")
        assert lease["call"]["thread"] is None and lease["execution"] == settings
        rec = dict(id=lease["call"]["id"], lease=lease["lease"])
        assert dual("started", **rec, thread=thread, turn=secrets.token_hex(10))["ok"]
        assert change(next_settings)["reason"] == "busy"
        assert evaluate(f"(Rewire call: '{rec['id']}') return: 'ok'") == "true"
        assert change(next_settings)["reason"] == "busy"
        assert dual("done", **rec)["ok"]

    assert change(choice, who=first, status=409)["reason"] == "upgrade-required"
    for invalid in [dict(choice, fast=True), dict(choice, executor="x"), dict(choice, effort="xhigh"),
                    dict(choice, model="x/y"), dict(choice, path="z")]:
        assert change(invalid)["reason"] == "invalid-profile"
    empty = view(ui)
    assert change(choice)["ok"] and change(defaults)["ok"]
    assert change(choice, empty)["reason"] == "reconnected"
    one_turn(defaults, "codex-A", choice)
    before = view(ui)
    after = change(choice, web=True)["view"]
    assert after["binding"] != before["binding"] and after["turns"][-1]["contextAfter"]
    assert not after["canStartContext"] and after["execution"]["current"] == choice
    assert "execution" not in view(first)
    assert evaluate(f"(Rewire sessionAt: '{sid}') executorKind asString") == "pi"
    one_turn(choice, "pi:session-B", defaults)
    assert "localThreadId" not in view(dual)
    same = change(dict(choice, effort="off"))["view"]
    assert same["binding"] == after["binding"]
    assert change(defaults)["ok"]
    one_turn(defaults, "codex-C", choice)
    last = view(dual)
    assert last["localThreadId"] == "codex-C"
    assert [x["answer"] for x in last["turns"]] == ["ok"] * 3
    assert [x.get("contextAfter", False) for x in last["turns"]] == [True, True, False]
    print("PASS Codex to Pi to fresh Codex, idle-only switching, legacy viewer and 403 Pi models")


def main(verify=run):
    with tempfile.TemporaryDirectory(prefix="rewire-activity-") as tmp:
        home = Path(tmp) / "sandbox"
        work = home / "workbench"
        work.mkdir(parents=True)
        (home / "server").symlink_to(ROOT / "server", target_is_directory=True)
        source = ROOT / "workbench"
        for item in [source / "clean" / "Rewire.image", source / "clean" / "Rewire.changes",
                     *source.glob("*.sources")]:
            shutil.copyfile(item, work / item.name)
        with socket.socket() as sock:
            sock.bind(("127.0.0.1", 0))
            port = sock.getsockname()[1]
        install = (home / "server" / "install-remote-activity.st").read_text()
        creation = (home / "server" / "install-remote-create.st").read_text()
        phone_ui = (home / "server" / "install-web-activity.st").read_text()
        executors = (home / "server" / "install-executors.st").read_text()
        reconnect = (home / "server" / "install-agent-reconnect.st").read_text()
        archive = (home / "server" / "install-session-archive.st").read_text()
        init = f"""
        (Smalltalk imageDirectory parent basename = 'sandbox' and: [
            RwMcpServer status = 'Rewire MCP stopped' ]) ifFalse: [self error: 'Sandbox only'].
        RwMcpServer class compile: 'bindingAddress ^ #[127 0 0 1]'.
        RwMcpServer class compile: 'port ^ {port}'.
        Rewire classPool at: #Sessions put: Dictionary new.
        Rewire classPool at: #Client put: RwRelay new.
        [ {install} ] value.
        [ {creation} ] value.
        [ {phone_ui} ] value.
        [ {phone_ui} ] value ifNotEmpty: [ self error: 'Non-idempotent activity install' ].
        [ {executors} ] value.
        [ {executors} ] value ifNotEmpty: [ self error: 'Non-idempotent executor install' ].
        [ {reconnect} ] value.
        [ {reconnect} ] value ifNotEmpty: [ self error: 'Non-idempotent reconnect install' ].
        [ {archive} ] value.
        [ {archive} ] value ifNotEmpty: [ self error: 'Non-idempotent archive install' ].
        1 to: 2 do: [ :run | | loaded |
            loaded := Smalltalk compiler evaluate: (Smalltalk imageDirectory parent / 'server' / 'install-reply-files.st') contents.
            (run = 2 and: [ loaded notEmpty ]) ifTrue: [ self error: 'Non-idempotent reply files install' ] ].
        (RwHomePage html includesSubstring: 'id="phone-progress-toggle"')
            ifFalse: [ self error: 'Missing phone progress' ].
        Rewire start"""
        proc = subprocess.Popen([str(ROOT / "vm/pharo"), "--headless", str(work / "Rewire.image"),
                                 "eval", "--keepAlive", init], cwd=work,
                                env=dict(HOME=str(home), REWIRE_HOME=str(home),
                                         PATH=os.defpath, LANG="C.UTF-8"))
        try:
            verify(port)
        finally:
            proc.kill()
            proc.wait(timeout=5)


if __name__ == "__main__":
    main()

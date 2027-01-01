"""Private database and full loopback tests. Neither test uses the live image."""
from http.client import HTTPConnection
import json
from pathlib import Path
import runpy
import secrets
import sqlite3
import subprocess
import sys
import tempfile
import time

from activity_journal import Journal, ms
ROOT = Path(__file__).resolve().parent


def check_store(path):
    j = Journal(path)

    def post(stream, rows):
        return j.process(dict(op="send", id="s", call="c"+stream, stream=stream, rows=rows),"send")

    def event(stream, kind):
        j.process(dict(op="event", id="s", call="c"+stream, stream=stream,
                  at=ms(), kind=kind, text=kind), stream+"-"+kind)

    def row(n, kind="tool"):
        return [n,ms(),kind,"done","never retain" if kind=="think" else "执行",n,7]

    def kinds():
        return [(x["run"],x["kind"]) for x in j.read(dict(id="s"))["rows"]]

    event("a","lease")
    event("a","lease")
    try:
        post("a",[row(1),row(3)])
        raise AssertionError("out-of-order rows accepted")
    except ValueError:
        pass
    assert kinds()==[("a","lease")]
    event("a","result")
    event("b","lease")
    event("b","result")
    post("b",[row(1,"end")])
    assert kinds()==[("a","lease")],kinds()
    j.db.close()
    j=Journal(path)
    for _ in range(2):
        assert post("a",[row(1,"think"), row(2,"end")])["ack"]==2
    assert kinds()==[("a","lease"),("a","think"),("a","result"),("a","end"),
                     ("b","lease"),("b","result"),("b","end")],kinds()
    assert "never retain" not in str(j.read(dict(id="s")))
    event("x","lease")
    event("x","result")
    with j.db:
        j.stale(ms()+40000)
    assert kinds()[-2:]==[("x","gap"),("x","result")]
    post("x",[row(1,"end")])
    assert not j.read(dict(id="s"))["pending"]
    event("d","lease")
    for i in range(1,601,24):
        post("d",[row(n) for n in range(i,i+24)])
    post("d",[row(601,"end")])
    first,seqs=0,[]
    while True:
        page=j.read(dict(id="s",before=first))["rows"]
        if not page:
            break
        first=page[0]["seq"]
        seqs=[x["seq"] for x in page]+seqs
    assert seqs==list(range(1,seqs[-1]+1)) and len(seqs)>600
    assert [x["seq"] for x in j.read(dict(id="s",after=2))["rows"]]==seqs[2:62]
    assert not j.read(dict(id="other"))["rows"]
    assert any(r["kind"]=="gap" for r in j.read(dict(id="s",issues=True))["rows"])
    j.process(dict(op="event",id="s",call="cp",kind="rowboat",at=ms(),text="request",
                   details=dict(visibility="direct",requestId="rq7",threadRootId="thread7")), "private")
    event("p","lease")
    event("p","paused")
    j.process(dict(op="event",id="s",call="cp",kind="result",at=ms(),text="result",
                   details=dict(mentionIds=["member7"])), "handoff")
    post("p",[[1,ms(),"note","done","private message",1,None],row(2,"end")])
    linked=j.read(dict(id="s",reference="thread7"))["rows"]
    assert linked==j.read(dict(id="s",reference="member7"))["rows"]
    assert linked==j.read(dict(id="s",call="cp"))["rows"]
    assert not j.read(dict(id="other",reference="thread7"))["rows"]
    assert "private message" not in str(linked)
    assert [r["kind"] for r in linked]==["rowboat","lease","note","paused","result","end"],linked
    protected=j.read(dict(id="s",call="cp",projection="activity"))["rows"]
    assert [r["kind"] for r in protected]==["note","paused"]
    assert protected[0]["text"]=="私聊内容已省略" and "private" not in str(protected)
    assert "gap" in [r["kind"] for r in j.read(dict(id="s",projection="activity"))["rows"]]
    check_projection(j)
    j.db.close()
    print("PASS SQLite rollback, restart, idempotence, delayed tails, ordered attempts and >600 rows",flush=True)


def check_projection(j):
    sid="sparse"
    def read(**options):
        return j.read(dict(id=sid,projection="activity",**options))
    def event(kind,call="",**extra):
        j.process(dict(op="event",id=sid,kind=kind,call=call,at=ms(),text=kind,**extra),
                  "sparse-"+kind+"-"+str(ms())+"-"+secrets.token_hex(5))
    assert not read()["rows"]
    event("context")
    event("request","c")
    event("lease","c",stream="run",details=dict(resume=True))
    rows=[]
    def add(kind,text,duration=None):
        rows.append([len(rows)+1,ms(),kind,"done",text,0,duration])
    for i in range(65):
        add("tool","不可进入活动")
        add("note","重复的说明 · 0 ms",0)
    for _ in range(601):
        add("tool","不可进入活动")
    add("context","执行器内部阶段")
    add("final","执行器回复 · 原样显示 · 10 ms")
    add("end","结束")
    for i in range(0,len(rows),24):
        j.process(dict(op="send",id=sid,stream="run",call="c",rows=rows[i:i+24]),"send")
    latest=read()
    assert latest["projection"]=="activity" and latest["more"] and len(latest["rows"])==60
    earlier=read(before=latest["rows"][0]["seq"])
    assert not earlier["more"]
    combined=earlier["rows"]+latest["rows"]
    assert [r["kind"] for r in combined]==["context","request","resume"]+["note"]*65+["final"]
    assert [r["text"] for r in combined[1:3]]==["Rewire call: c","继续"]
    assert all(r["text"]=="重复的说明 · 0 ms" for r in combined[3:-1])
    assert combined[-1]["text"]=="执行器回复 · 原样显示 · 10 ms"
    assert combined[-1]["seq"]-combined[-2]["seq"]>600
    assert "不可进入活动" not in str(combined)
    assert all(set(r)=={"seq","at","kind","status","call","text"} for r in combined)
    assert read(follow=True)["rows"]==combined[:60]
    assert read(after=combined[59]["seq"])["rows"]==combined[60:]
    assert read(call="c",before=combined[3]["seq"])["rows"]==combined[1:3]
    assert not read(after=combined[-1]["seq"])["rows"]
    event("result","c",status="failed")
    assert [r["kind"] for r in read(after=combined[-1]["seq"])["rows"]]==["result"]
    full=j.read(dict(id=sid))["rows"]
    assert full[-3]["seq"]==combined[-1]["seq"] and full[-3]["text"]=="执行器回复 · "+combined[-1]["text"]
    assert any(r["kind"]=="tool" for r in full)
    print("PASS activity projection, original sequence, sparse pages, exact text, follow and privacy",flush=True)


def verify(port):
    def request(host,path,body=None,headers=None,status=200):
        conn=HTTPConnection("127.0.0.1",port,timeout=8,source_address=(f"127.0.0.{host}",0))
        try:
            conn.request("POST" if body else "GET",path,json.dumps(body) if body else None,
                         {"Content-Type":"application/json",**(headers or {})})
            r=conn.getresponse()
            raw=r.read()
            assert r.status==status,(r.status,raw[:300])
            return json.loads(raw) if raw else None
        finally:
            conn.close()
    for _ in range(200):
        try:
            if request(1,"/health")["status"]=="ok":
                break
        except OSError:
            time.sleep(.06)
    else:
        raise RuntimeError("Test relay did not start")

    def evaluate(code):
        r=request(1,"/mcp",dict(jsonrpc="2.0",method="tools/call",id=1,
                  params=dict(name="rewire_eval",arguments=dict(code=code))))["result"]
        assert not r["isError"],r
        return r["content"][0]["text"]

    def register(host,new=True):
        identity=dict(agent="Test",instance=secrets.token_hex(16))
        def send(op,**kwargs):
            return request(host,"/agent",dict(identity,op=op,**kwargs))
        hello=send("hello",machine=secrets.token_hex(32),version="0.41.0" if new else "0.40.0",
                   protocol="object-v1",executionVersion=1,ready=True,
                   sessionControl=1,models=[dict(id="gpt-6.3-astra",efforts=["low","high"],fast=True)],
                   **(dict(journalVersion=1) if new else {}))
        assert hello["ok"] and bool(hello.get("journalVersion"))==new,hello
        return send

    folder=Path(evaluate("Smalltalk imageDirectory fullName").strip("'"))
    assert folder.parent.name=="sandbox" and folder.name=="workbench",folder
    proc=subprocess.Popen([sys.executable,"-B",str(ROOT/"activity_journal.py"),str(folder/"activity-v1")])
    try:
        for _ in range(80):
            if (folder/"activity-v1/in").is_dir():
                break
            time.sleep(.025)
        install="Smalltalk compiler evaluate: (Smalltalk imageDirectory parent / 'server' / 'install-activity-journal.st') contents"
        print(evaluate(install),flush=True)
        assert evaluate(f"({install}) isEmpty")=="true"
        if len(sys.argv)==3:
            # Reuse real native agent adapters with the repository's local model simulators.
            assert sys.argv[2] in ("pi","opencode")
            db=sqlite3.connect(f"file:{folder}/activity-v1/events.sqlite3?mode=ro",uri=True)
            try:
                runpy.run_path(str(ROOT/("test-"+sys.argv[2]+".py")))["run"](port)
            finally:
                time.sleep(.4)
                counts=dict(db.execute("SELECT kind,count(*) FROM event GROUP BY kind"))
                print("Native journal",sys.argv[2],counts,flush=True)
                sessions=[r[0] for r in db.execute("SELECT DISTINCT sid FROM event WHERE kind='final'")]
                db.close()
            assert sessions,counts
            for session in sessions:
                check="""|p rows|
                p:=RwRelay journalRead: '%s' data:{'projection'->'activity'} asDictionary.
                rows:=p at:'rows'.
                ((p at:'projection')='activity') and:[
                    (rows anySatisfy:[:r|(r at:'kind')='final']) and:[
                    rows allSatisfy:[:r|(#('request' 'note' 'final' 'resume' 'lease' 'context' 'result' 'paused' 'gap') includes:(r at:'kind'))
                         and:[(r includesKey:'details') not]]]]""" % session.replace("'","''")
                assert evaluate(check)=="true"
            print("PASS real adapter activity projection",sys.argv[2],flush=True)
            assert counts.get("end",0)>0 and counts.get("result",0)>0 and counts.get("tool",0)>0
            return
        owner,viewer,old=register(2),register(3),register(4,False)
        sid=owner("browse",create="test")["view"]["id"]

        def turn(worker,target,modern):
            view=viewer("browse",id=target)["view"]
            assert viewer("browse",id=target,message=dict(request=secrets.token_hex(16),
                          binding=view["binding"],text="private prompt"))["ok"]
            lease=worker("take")
            assert ("journal" in lease)==modern,lease
            key=dict(id=lease["call"]["id"],lease=lease["lease"])
            assert worker("started",**key,thread=secrets.token_hex(16),turn="test")["ok"]
            assert evaluate(f"(Rewire call: '{key['id']}') return: 'private result'")=="true"
            assert worker("done",**key)["ok"]
            return lease
        lease=turn(owner,sid,True)
        payload=dict(id=sid,stream=lease["journal"],call=lease["call"]["id"],
                     rows=[[1,ms(),"tool","running","工具",1,None],[2,ms(),"end","done","结束",0,None]])
        assert not viewer("journal-send",**payload)["ok"]
        assert not owner("journal-send",**dict(payload,stream="X"*36))["ok"]
        for _ in range(2):
            ack=owner("journal-send",**payload)
            assert ack.get("ack")==2,ack
        data=viewer("journal-read",id=sid)
        assert data["ok"] and not data["pending"],data
        rows=data["rows"]
        assert [r["kind"] for r in rows]==["request","lease","started","tool","result","end"],rows
        assert "private" not in str(rows) and lease["lease"] not in str(rows)
        active=viewer("journal-read",id=sid,projection="activity")
        assert active["projection"]=="activity" and not active["more"]
        assert [r["kind"] for r in active["rows"]]==["request"],active
        assert active["rows"][0]["text"]=="Rewire call: "+lease["call"]["id"]
        assert active["rows"][0]["seq"]==rows[0]["seq"]
        assert "private" not in str(active) and lease["lease"] not in str(active)
        assert not viewer("journal-read",id=sid,projection="unknown")["ok"]
        assert not viewer("journal-read",id="invalid")["ok"]
        assert not old("journal-read",id=sid)["ok"]
        assert evaluate("Rewire relay executionPeers: #('127.0.0.2') webChat: 'devices'")=="true"
        def web(host,status,**kwargs):
            return request(host,"/node/sessions",dict(op="web-journal",**kwargs),
                {"X-Rewire":"node-sessions","X-Rewire-View":"chat-controls-v1","X-Rewire-Session":sid,
                "Origin":f"http://127.0.0.1:{port}","Sec-Fetch-Site":"same-origin"},status=status)
        assert web(2,200,after=1)["rows"]==rows[1:]
        assert web(2,200,before=4)["rows"]==rows[:3]
        assert web(2,200,projection="activity")==active
        assert not web(2,200,projection="activity",after=1)["rows"]
        assert web(3,403,projection="activity") is None
        assert web(3,403) is None
        oldsid=old("browse")["view"]["id"]
        turn(old,oldsid,False)
        assert [r["kind"] for r in viewer("journal-read",id=oldsid)["rows"]]==["request","lease","started","result"]
        print("PASS real relay, post-return retry, old node, desktop, web pagination, access and privacy",flush=True)
    finally:
        proc.terminate()
        proc.wait(timeout=5)


if __name__=="__main__":
    with tempfile.TemporaryDirectory() as tmp:
        check_store(Path(tmp)/"db")
    runpy.run_path(str(ROOT/"test-remote-activity.py"))["main"](verify)

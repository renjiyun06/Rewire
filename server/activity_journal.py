"""Rewire session journal. Single SQLite writer, local private mailbox only.

The VM drops small atomic -event.json files for lifecycle transitions. Authenticated
upload and page requests use separate mailbox requests; reply publication follows COMMIT.
A restarted reader can repeat any mailbox operation safely.
"""
from pathlib import Path
import contextlib
import fcntl
import json
import os
import re
import sqlite3
import sys
import time

KINDS = set("read search edit command tool think context plan note final end gap transport".split())
STATES = set("running done failed stopped".split())
LABEL = dict(running="开始", done="完成", failed="失败", stopped="中断")
PAGE = 60
# Only milestones and visible speech. Use this exact predicate in the partial
# index and in reads so a tool-heavy call does not consume an activity page.
ACTIVITY = """(kind IN ('request','note','final','gap','paused')
    OR (kind='lease' AND (run='' OR json_extract(details,'$.resume')=1))
    OR (kind='context' AND call='')
    OR (kind='result' AND status IN ('failed','stopped')))"""


def activity_row(row):
    """Derive a message from the same event. Return no tool data, raw inputs,
    conversation bodies, local paths or executor identifiers."""
    kind, text = row["kind"], row["text"]
    if kind == "request":
        text = "Rewire call: " + row["call"]
    elif kind == "lease" and row["details"].get("resume"):
        kind, text = "resume", "继续"
    elif kind in ("note","final"):
        # 0.41 stores decorated display text. Remove only the exact framing
        # belonging to this event, including the matching structured duration.
        late = "延迟补传 · " if text.startswith("延迟补传 · ") else ""
        prefix = late + ("进度说明 · " if kind == "note" else "执行器回复 · ")
        if text.startswith(prefix):
            text = late + text[len(prefix):]
            duration = row["details"].get("durationMs")
            if duration is not None:
                text = text.removesuffix(f" · {duration} ms")
    return dict(seq=row["seq"], at=row["at"], call=row["call"], kind=kind,
                status=row["status"], text=text)



def ms():
    return time.time_ns() // 1000000


def compact(value):
    return json.dumps(value, ensure_ascii=False, separators=(",", ":"))


def require(test):
    if not test:
        raise ValueError("invalid")


def number(x):
    return type(x) is int and 0 <= x <= 2**53 - 1


def plain(text):
    return isinstance(text, str) and len(text) <= 4096 and not re.search(r"[\x00-\x08\x0b-\x1f\x7f]", text)


class Journal:
    def __init__(self, path):
        self.db = sqlite3.connect(path, timeout=3)
        self.db.row_factory = sqlite3.Row
        self.db.executescript("""
          PRAGMA journal_mode=WAL;
          PRAGMA synchronous=FULL;
          CREATE TABLE IF NOT EXISTS event (
            sid TEXT NOT NULL, seq INTEGER NOT NULL, call TEXT NOT NULL,
            run TEXT NOT NULL, at INTEGER NOT NULL, kind TEXT NOT NULL,
            status TEXT NOT NULL, text TEXT NOT NULL, details TEXT NOT NULL,
            PRIMARY KEY (sid,seq)) WITHOUT ROWID;
          CREATE INDEX IF NOT EXISTS by_call ON event(sid,call,seq);
          CREATE TABLE IF NOT EXISTS seen (file TEXT PRIMARY KEY) WITHOUT ROWID;
          CREATE TABLE IF NOT EXISTS attempt (
            stream TEXT PRIMARY KEY, sid TEXT NOT NULL, call TEXT NOT NULL,
            ack INTEGER DEFAULT 0, sealed INTEGER DEFAULT 0,
            closing INTEGER, overdue INTEGER DEFAULT 0);
          CREATE INDEX IF NOT EXISTS active_by_session ON attempt(sid) WHERE sealed=0 AND overdue=0;
          CREATE INDEX IF NOT EXISTS by_attempt_call ON attempt(sid,call);
          CREATE INDEX IF NOT EXISTS waiting ON attempt(closing) WHERE sealed=0 AND overdue=0;
          CREATE TABLE IF NOT EXISTS deferred (
            n INTEGER PRIMARY KEY, sid TEXT, slot INTEGER, data TEXT);
          CREATE INDEX IF NOT EXISTS waiting_actions ON deferred(sid,slot,n);
          CREATE TABLE IF NOT EXISTS settlement (
            n INTEGER PRIMARY KEY, stream TEXT, data TEXT);
          CREATE INDEX IF NOT EXISTS waiting_results ON settlement(stream,n);
          CREATE TABLE IF NOT EXISTS reference (
            sid TEXT, call TEXT, role TEXT, value TEXT,
            PRIMARY KEY(sid,call,role,value)) WITHOUT ROWID;
          CREATE INDEX IF NOT EXISTS by_reference ON reference(sid,value,call);
          CREATE INDEX IF NOT EXISTS by_issue ON event(sid,seq)
            WHERE status IN ('failed','gap','stopped');
        """)

        self.db.execute("CREATE INDEX IF NOT EXISTS activity_by_session ON event(sid,seq) WHERE " + ACTIVITY)

    def append(self, v):
        self.db.execute("""INSERT INTO event
          SELECT ?,coalesce(max(seq),0)+1,?,?,?,?,?,?,?
          FROM event WHERE sid=?""",
          (v["id"], v.get("call",""), v.get("stream",""), v["at"], v["kind"],
           v.get("status","done"), v["text"], compact(v.get("details",{})),v["id"]))

    def link(self,v):
        fields=v.get('details',{})
        refs=[(k,fields[k]) for k in ('requestId','spaceId','threadRootId','agentId',
              'messageId','deliveryId','visibility') if k in fields]
        refs.extend(('mentionId',value) for value in fields.get("mentionIds",[]))
        self.db.executemany("INSERT OR IGNORE INTO reference VALUES(?,?,?,?)",
            [(v["id"],v["call"],role,value) for role,value in refs
             if isinstance(value,str) and 0<len(value)<=128])

    def record(self,v):
        """Later executions never pass an earlier turn still syncing its tail."""
        sid, stream = v["id"], v.get("stream","")
        first = self.db.execute("""SELECT rowid,stream FROM attempt WHERE sid=? AND
          sealed=0 AND overdue=0 ORDER BY rowid LIMIT 1""",(sid,)).fetchone()
        if first and first["stream"] != stream and v["kind"] not in ("request",):
            # Even slots belong to attempts in issuance order. An odd slot is
            # a context boundary between two attempts. A fast later attempt can
            # finish first, so receipt order alone is not a sufficient sort key.
            own=self.db.execute("SELECT rowid FROM attempt WHERE stream=?",(stream,)).fetchone()
            slot=own[0]*2 if own else self.db.execute(
                "SELECT max(rowid)*2+1 FROM attempt WHERE sid=?",(sid,)).fetchone()[0]
            self.db.execute("INSERT INTO deferred(sid,slot,data) VALUES(?,?,?)",
                            (sid,slot,compact(v)))
        else:
            self.append(v)

    def advance(self,sid):
        first = self.db.execute("""SELECT rowid FROM attempt WHERE sid=? AND
          sealed=0 AND overdue=0 ORDER BY rowid LIMIT 1""",(sid,)).fetchone()
        through=first[0]*2 if first else 2**63-1
        for r in self.db.execute("""SELECT n,data FROM deferred WHERE sid=? AND slot<=?
                                   ORDER BY slot,n""",(sid,through)).fetchall():
            self.append(json.loads(r["data"]))
            self.db.execute("DELETE FROM deferred WHERE n=?",(r["n"],))

    def result(self,stream):
        for row in self.db.execute("SELECT data FROM settlement WHERE stream=? ORDER BY n",(stream,)).fetchall():
            self.record(json.loads(row["data"]))
        self.db.execute("DELETE FROM settlement WHERE stream=?",(stream,))

    def stale(self,now):
        for r in self.db.execute("""SELECT * FROM attempt WHERE sealed=0 AND overdue=0
          AND closing IS NOT NULL AND closing<=? ORDER BY rowid""",(now-30000,)).fetchall():
            self.record(dict(id=r["sid"],call=r["call"],stream=r["stream"],at=now,kind="gap",
                             text="执行端尾部未确认，记录可能不完整",status="gap"))
            self.result(r["stream"])
            self.db.execute("UPDATE attempt SET overdue=1 WHERE stream=?",(r["stream"],))
            self.advance(r["sid"])

    def server(self,v):
        sid,call,kind=v['id'],v.get('call',''),v['kind']
        stream=v.get('stream','')
        if kind in ("rowboat","result"):
            self.link(v)
        if kind=="lease":
            # A new lease is also conclusive evidence the previous one ended,
            # e.g. following recovery of the VM without its final notification.
            self.db.execute("""UPDATE attempt SET closing=? WHERE sid=? AND
                sealed=0 AND closing IS NULL""",(ms(),sid))
        if kind=="lease" and stream:
            self.db.execute("INSERT INTO attempt(stream,sid,call) VALUES(?,?,?)",(stream,sid,call))
        if call and kind not in ("lease","request"):
            run=self.db.execute("""SELECT * FROM attempt WHERE sid=? AND call=?
                ORDER BY rowid DESC LIMIT 1""",(sid,call)).fetchone()
            if run:
                v["stream"]=run["stream"]
                if not run["sealed"] and not run["overdue"] and kind in ("result","paused","closed"):
                    # The result can precede the tool event batch. Run settlement
                    # is independent of the actual return to the caller.
                    self.db.execute("INSERT INTO settlement(stream,data) VALUES(?,?)",
                                    (run["stream"],compact(v)))
                    self.db.execute("UPDATE attempt SET closing=coalesce(closing,?) WHERE stream=?",
                                    (ms(),run["stream"]))
                    return
        self.record(v)

    def submit(self,v):
        sid,call,stream,rows=v["id"],v["call"],v["stream"],v["rows"]
        require(isinstance(rows,list) and 0<len(rows)<=24)
        a=self.db.execute("SELECT * FROM attempt WHERE stream=? AND sid=? AND call=?",
                          (stream,sid,call)).fetchone()
        require(a is not None)
        direct=self.db.execute("""SELECT 1 FROM reference WHERE sid=? AND call=?
                 AND role='visibility' AND value='direct'""",(sid,call)).fetchone()
        ack,ended=a["ack"],a["sealed"]
        for row in rows:
            require(isinstance(row,list) and len(row)==7)
            n,at,kind,status,title,step,duration=row
            require(number(n) and n>0 and number(at) and kind in KINDS and status in STATES
                    and plain(title) and number(step) and (duration is None or number(duration)))
            if n<=ack:
                continue
            require(not ended and n==ack+1)
            if kind in ("end","final"):
                self.result(stream)
            # No private reasoning or raw argument data in projections.
            if kind=="think":
                title="思考"
            if direct and kind in ("note","final"):
                title="私聊内容已省略"
            if kind in ("transport","note","final","gap"):
                line={"note":"进度说明 · ","final":"执行器回复 · ","gap":"记录不完整 · "}.get(kind,"")+title
            else:
                line=title+" · "+LABEL[status]
            if duration is not None:
                line+=f" · {duration} ms"
            if a["overdue"]:
                line="延迟补传 · "+line
            self.record(dict(id=sid,call=call,stream=stream,at=at,kind=kind,status=status,
                             text=line,details=dict(sourceSeq=n,step=step,durationMs=duration)))
            ack=n
            ended=int(kind=="end")
        self.db.execute("UPDATE attempt SET ack=?,sealed=? WHERE stream=?",(ack,ended,stream))
        if ended:
            self.advance(sid)
        return dict(ok=True,stream=stream,ack=ack)

    def read(self,v):
        sid=v["id"]
        before,after,call=v.get("before",0),v.get("after",0),v.get("call","")
        require(number(after) and number(before) and not (before and after)
                and isinstance(call,str) and len(call)<=64)
        view=v.get("projection","timeline")
        require(view in ("activity","timeline"))
        forward=after>0 or (not before and v.get("follow") is True)
        q="SELECT seq,call,run,at,kind,status,text,details FROM event WHERE sid=?"
        if view=="activity":
            q+=" AND "+ACTIVITY
        params=[sid]
        if call:
            q+=" AND call=?"
            params.append(call)
        ref=v.get("reference","")
        require(isinstance(ref,str) and len(ref)<=128)
        if ref:
            q+=" AND call IN (SELECT call FROM reference WHERE sid=? AND value=? AND role!='visibility')"
            params.extend([sid,ref])
        if v.get("issues") is True:
            q+=" AND status IN ('failed','gap','stopped')"
        if before:
            q+=" AND seq<?"
            params.append(before)
        if after:
            q+=" AND seq>?"
            params.append(after)
        q+=" ORDER BY seq "+("ASC" if forward else "DESC")+" LIMIT ?"
        rows=[dict(r) for r in self.db.execute(q,params+[PAGE+1])]
        more=len(rows)>PAGE
        rows=rows[:PAGE]
        if not forward:
            rows.reverse()
        for row in rows:
            row["details"]=json.loads(row["details"])
        pending=self.db.execute("SELECT 1 FROM attempt WHERE sid=? AND sealed=0 AND overdue=0 AND closing IS NOT NULL LIMIT 1",
                                (sid,)).fetchone() is not None
        if view=="activity":
            return dict(ok=True,id=sid,projection=view,more=more,
                        rows=[activity_row(r) for r in rows],pending=pending)
        return dict(ok=True,id=sid,rows=rows,pending=pending)

    def process(self,v,name):
        with self.db:
            if v['op']=="read":
                return self.read(v)
            if v["op"]=="send":
                return self.submit(v)
            require(v["op"]=="event")
            if self.db.execute("INSERT OR IGNORE INTO seen(file) VALUES(?)",(name,)).rowcount:
                self.server(v)
        return dict(ok=True)


def atomic(file,data):
    tmp=file.with_suffix(".partial")
    with tmp.open("w",encoding="utf8") as f:
        f.write(compact(data))
    tmp.replace(file)


def serve(home):
    os.umask(0o077)
    home.mkdir(parents=True,exist_ok=True)
    inbox=home/"in"
    out=home/"out"
    inbox.mkdir(exist_ok=True)
    out.mkdir(exist_ok=True)
    guard=(home/"writer.lock").open('a')
    fcntl.flock(guard,fcntl.LOCK_EX|fcntl.LOCK_NB)
    journal=Journal(home/"events.sqlite3")
    last=0
    while True:
        now=ms()
        if now-last>5000:
            with journal.db:
                journal.stale(now)
            for item in out.glob("*.json"):
                with contextlib.suppress(FileNotFoundError):
                    if item.stat().st_mtime < time.time()-90:
                        item.unlink()
            last=now
        files=sorted(inbox.glob("*.json"))
        if not files:
            time.sleep(.06)
        for f in files[:128]:
            reply=None
            try:
                v=json.loads(f.read_bytes())
                reply=journal.process(v,f.name)
            except (KeyError,ValueError,TypeError,OverflowError,sqlite3.IntegrityError):
                if f.name.endswith("-event.json"):
                    print("Invalid lifecycle packet retained for inspection",file=sys.stderr,flush=True)
                    f.rename(f.with_suffix(".invalid"))
                    continue
                reply=dict(ok=False,reason="invalid-journal")
            if not f.name.endswith("-event.json"):
                atomic(out/f.name,reply)
            f.unlink()


if __name__=="__main__":
    serve(Path(sys.argv[1]))

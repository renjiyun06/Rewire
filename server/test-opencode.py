"""Loopback test for the installed OpenCode CLI, native agent and disposable Pharo relay.
Run python3 -B server/test-opencode.py /path/to/rewire-agent. No account or live service.
"""
import http.server
import json
import os
from pathlib import Path
import re
import runpy
import secrets
import shutil
import signal
import subprocess
import sys
import tempfile
import threading
import time

harness = runpy.run_path(str(Path(__file__).with_name('test-remote-activity.py')))
exe = str(Path(sys.argv[1]).resolve())
opencode = shutil.which('opencode')
assert opencode and Path(exe).is_file()
prompts = []
hold = threading.Event()
text_only = threading.Event()
activity = threading.Event()
read_seen = threading.Event()
object_test = threading.Event()


class Provider(http.server.BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        messages = body['messages']
        names = [t['function']['name'] for t in body.get('tools', [])]
        user = [str(m['content']) for m in messages if m['role'] == 'user']
        ids = re.findall(r'Rewire call: ([a-f0-9-]{36})', str(user))
        answer = dict(role='assistant', content='end')
        stop = 'stop'
        after_read = messages[-1].get('tool_call_id') == 'call_read_probe'
        if names and ids and (messages[-1]['role'] != 'tool' or after_read):
            assert 'AGENTS.md' in json.dumps(messages)
            assert 'tools.rewire.rewire_eval' in json.dumps(messages)
            if not after_read:
                prompts.append(ids)
            if hold.is_set():
                for _ in range(250):
                    if not hold.is_set():
                        return
                    time.sleep(.05)
                return
            if not text_only.is_set():
                if activity.is_set() and not after_read:
                    name = 'read'
                    call_id = 'call_read_probe'
                    args = {'path': 'probe.txt'}
                else:
                    if after_read:
                        assert 'PRIVATE_TEST_FILE' in str(messages[-1])
                        read_seen.set()
                        for _ in range(200):
                            if not activity.is_set():
                                break
                            time.sleep(.05)
                    name = next((n for n in names if n.endswith('rewire_eval')), None)
                    result = 'false' if object_test.is_set() else "'received via OpenCode'"
                    code = "(Rewire call: '" + ids[-1] + "') return: " + result
                    if not name:
                        assert 'execute' in names
                        name = 'execute'
                        code = 'return await tools.rewire.rewire_eval(' + json.dumps(dict(code=code)) + ')'
                    call_id = 'call_' + secrets.token_hex(6)
                    args = {'code':code}
                call = dict(index=0,id=call_id,type='function',function=dict(name=name,arguments=json.dumps(args)))
                answer = dict(role='assistant',tool_calls=[call])
                stop = 'tool_calls'
        self.send_response(200)
        self.send_header('Content-Type', 'text/event-stream')
        self.end_headers()
        for delta, reason in [(answer, None), ({}, stop)]:
            obj = dict(id='chatcmpl-test', object='chat.completion.chunk', created=int(time.time()),
                       model='probe', choices=[dict(index=0, delta=delta, finish_reason=reason)])
            self.wfile.write(('data: ' + json.dumps(obj) + '\n\n').encode())
        self.wfile.write(b'data: [DONE]\n\n')


def until(action, seconds=16):
    end = time.monotonic() + seconds
    while time.monotonic() < end:
        try:
            if v := action():
                return v
        except OSError:
            pass
        time.sleep(.09)
    raise RuntimeError('timeout waiting for test state')


def run(port):
    def request(host, path, body=None):
        conn = http.client.HTTPConnection('127.0.0.1', port, timeout=6, source_address=(f'127.0.0.{host}', 0))
        try:
            conn.request('POST' if body else 'GET', path, json.dumps(body) if body else None,
                         {'Content-Type': 'application/json'})
            return json.loads(conn.getresponse().read())
        finally:
            conn.close()

    def evaluate(code):
        r = request(1, '/mcp', dict(jsonrpc="2.0", id=1, method="tools/call",
                    params=dict(name="rewire_eval", arguments=dict(code=code))))['result']
        assert not r['isError'], r
        return r['content'][0]['text']

    until(lambda: request(1, '/health')['status'] == 'ok')
    viewer = dict(agent='Viewer', instance=secrets.token_hex(16))

    def send(op, **args):
        return request(2, '/agent', dict(viewer, op=op, **args))

    registration = dict(protocol='object-v1', version='0.40.0', machine=secrets.token_hex(32),
                        executionVersion=1, executorVersion=1, openCodeVersion=1, activityVersion=1,
                        models=[], ready=False, sessionControl=1)
    assert send('hello', **registration)['openCodeVersion'] == 1
    with tempfile.TemporaryDirectory(prefix='opencode-e2e-') as tmp, \
            http.server.ThreadingHTTPServer(('127.0.0.1', 0), Provider) as stub:
        threading.Thread(target=stub.serve_forever, daemon=True).start()
        cfg = Path(tmp) / '.config' / 'opencode' / 'opencode.json'
        cfg.parent.mkdir(parents=True)
        cfg.write_text(json.dumps({'model':'localtest/probe','providers':{'localtest':{
            'name':'LocalTest','package':'@opencode/ai/providers/openai-compatible',
            'settings':{'baseURL':f'http://127.0.0.1:{stub.server_port}/v1','apiKey':'mock-only'},
            'models':{'probe':{'name':'probe','limit':{'context':64000,'output':1024}}}}}}))
        env = dict(HOME=tmp, PATH=os.defpath, LANG='C.UTF-8', REWIRE_OPENCODE=opencode,
                   HTTPS_PROXY='http://127.0.0.1:1', REWIRE_CODEX=tmp+'/missing', REWIRE_PI=tmp+'/missing',
                   REWIRE_NAME='OCTest', REWIRE_ENDPOINT=f'127.0.0.1:{port}')
        proc = None

        def start():
            nonlocal proc
            assert send('hello', **registration)['ok']
            proc = subprocess.Popen([exe, 'run'], env=env, cwd=tmp)
            until(lambda: evaluate("(Rewire nodesForAgent: 'OCTest') notEmpty") == 'true')
            return evaluate("(Rewire nodeForAgent: 'OCTest') mainSession id asString").strip("'")

        def view():
            page = send('browse', id=sid)
            assert page.get('view'), page.get('reason')
            return page['view']

        def finish(expected=True):
            v = until(lambda: (v if not (v := view())['control']['busy'] else None), 24)
            if expected:
                assert v['turns'][-1]['answer'] == 'received via OpenCode', v['turns'][-1]
            else:
                assert v['turns'][-1]['state'] == 'failed', v['turns'][-1]
            return evaluate(f"(Rewire sessionAt: '{sid}') threadId")

        def submit():
            assert send('browse', id=sid, message=dict(binding=view()['binding'],
                        text='isolated test', request=secrets.token_hex(16)))['ok']

        try:
            sid = start()
            until(lambda: view().get('execution'))
            first = view()
            opts = first['execution']['options']
            assert any(m.get('executor') == 'opencode' and m['id'] == 'localtest/probe' for m in opts),opts
            settings = dict(executor='opencode', model='localtest/probe', effort='default', fast=False)
            assert not send('configure', id=sid,binding=first['binding'],serial=0,settings=dict(settings,fast=True))['ok']
            changed = send('configure', id=sid,binding=first['binding'],serial=0,settings=settings)
            assert changed.get('ok'), changed.get('reason')
            old = dict(registration, openCodeVersion=0)
            assert send('hello',**old)['ok']
            assert 'execution' not in view()
            assert send('configure', id=sid,binding=view()['binding'],serial=1,settings=settings)['reason']=='upgrade-required'
            assert send('hello', **registration)['ok']
            assert not send('hello', **dict(registration, openCodeModels=[dict(opts[0],fast=True)],ready=True))['ok']
            print('PASS incompatible viewers and malformed catalogues')
            (Path(tmp)/'.local/share/rewire-agent/workspace/probe.txt').write_text('PRIVATE_TEST_FILE')
            activity.set()
            submit()
            until(read_seen.is_set)
            live = view()
            watch = dict(id=sid,binding=live['binding'],call=prompts[-1][-1],stream=live['activityStream'],after=0)
            rows = until(lambda:send('activity-watch', **watch).get('frame',{}).get('rows'),7)
            assert any(r[1:4]==['read','done','读取 probe.txt'] for r in rows),rows
            assert 'PRIVATE_TEST_FILE' not in str(rows) and tmp not in str(rows)
            activity.clear()
            print('PASS remote read activity without contents or directory')
            thread = finish()
            assert thread.strip("'").startswith('opencode:ses_')
            submit()
            assert finish() == thread
            assert prompts[1][0] == prompts[0][0] and len(prompts[1]) > len(prompts[0])
            print('PASS OpenCode selection, MCP return and conversation')
            proc.send_signal(signal.SIGTERM)
            assert proc.wait(timeout=12) == 0
            assert start() == sid
            until(lambda: view().get('execution'))
            submit()
            assert finish() == thread and prompts[-1][0] == prompts[0][0]
            v = view()
            assert send('new-context',id=sid,revision=v['revision'],binding=v['binding'])['ok']
            submit()
            assert finish() != thread and len(prompts[-1]) == 1
            print('PASS recovery, explicit new context')
            for op in ['pause', 'cancel-call']:
                hold.set()
                n = len(prompts)
                submit()
                until(lambda: len(prompts) > n)
                v = view()
                args = dict(id=sid,binding=v['binding'],controlVersion=v['control']['version'])
                if op == 'cancel-call':
                    args.update(callId=v['control']['currentCall']['id'])
                assert send(op,**args)['ok']
                if op == 'pause':
                    until(lambda: (view()['control']['currentCall'] or {}).get('state') == 'suspended')
                    hold.clear()
                    assert send('resume',id=sid,binding=v['binding'],controlVersion=view()['control']['version'])['ok']
                    finish()
                    assert prompts[-1][-1] == prompts[-2][-1]
                else:
                    until(lambda: not view()['control']['busy'])
                    hold.clear()
                    assert view()['turns'][-1]['state'] == 'cancelled' and len(prompts) == n+1
            submit()
            finish()
            print('PASS pause, same call on resume, cancellation and next prompt')
            object_test.set()
            evaluate(f"[Smalltalk globals at: #TestOpenCodeAnswer put: ((Rewire sessionAt: '{sid}') probeObject)] fork. true")
            until(lambda:evaluate("Smalltalk globals at: #TestOpenCodeAnswer ifAbsent: [nil]") == 'false')
            until(lambda:not view()['control']['busy'])
            object_test.clear()
            print('PASS non-text Smalltalk false returned to caller')
            text_only.set()
            submit()
            finish(False)
            print('PASS no object returned fails')
            text_only.clear()
            proc.terminate()
            assert proc.wait(timeout=12) == 0
            records = Path(tmp)/'.local/share/opencode'
            records.rename(Path(tmp)/'removed-test-records')
            before = len(prompts)
            assert start() == sid
            until(lambda: view().get('execution'))
            submit()
            finish(False)
            assert len(prompts) == before
            print('PASS missing OpenCode records never trigger a fresh prompt')
        finally:
            hold.clear()
            if proc and proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=10)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait()
            stub.shutdown()


if __name__ == '__main__':
    harness['main'](run)

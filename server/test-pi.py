"""Exercise the real Pharo relay, Linux agent, Pi RPC and MCP entirely on loopback.
Usage: python3 -B server/test-pi.py /path/to/rewire-agent
Only the model and the desktop viewer are simulated. No credential or production state.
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

harness = runpy.run_path(str(Path(__file__).with_name("test-remote-activity.py")))
exe = str(Path(sys.argv[1]).resolve())
pi = shutil.which('pi')
node = shutil.which('node')
assert pi and node and Path(exe).is_file()
model = 'rewire/test:local'
prompts = []
hold = threading.Event()


class Provider(http.server.BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_POST(self):
        data = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        assert self.path == '/v1/chat/completions' and data["model"] == model
        messages = data["messages"]
        tools = [t["function"]["name"] for t in data["tools"]]
        name = 'mcp__rewire__rewire_eval'
        assert name in tools, tools
        assert 'AGENTS.md' in json.dumps(messages)
        self.send_response(200)
        self.send_header('Content-Type', 'text/event-stream')
        self.end_headers()
        if messages[-1]["role"] == "tool":
            assert 'true' in str(messages[-1])
            value = dict(role='assistant', content='ack')
            stop = 'stop'
        else:
            ident = re.findall(r"Rewire call: ([a-f0-9-]{36})", json.dumps(messages))[-1]
            prompts.append((ident, len(messages)))
            if hold.is_set():
                for _ in range(180):
                    if not hold.is_set():
                        return
                    time.sleep(.05)
                return
            code = "(Rewire call: '" + ident + "') return: 'received via Pi'"
            call = dict(index=0, id='call_' + secrets.token_hex(6), type='function',
                        function=dict(name=name, arguments=json.dumps(dict(code=code))))
            value = dict(role='assistant', tool_calls=[call])
            stop = 'tool_calls'
        for delta, finish in [(value, None), ({}, stop)]:
            obj = dict(id='mock', object='chat.completion.chunk', created=int(time.time()),
                       model=model, choices=[dict(index=0, delta=delta, finish_reason=finish)])
            self.wfile.write(('data: ' + json.dumps(obj) + '\n\n').encode())
        self.wfile.write(b'data: [DONE]\n\n')
        self.wfile.flush()


def until(action, seconds=10):
    end = time.monotonic() + seconds
    while time.monotonic() < end:
        try:
            v = action()
            if v:
                return v
        except (OSError, StopIteration):
            pass
        time.sleep(.08)
    raise RuntimeError('timeout waiting for test state')


def run(port):
    def request(host, path, body=None):
        conn = http.client.HTTPConnection('127.0.0.1', port, timeout=5, source_address=(f'127.0.0.{host}', 0))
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

    assert send('hello', protocol='object-v1', version='0.24.0', machine=secrets.token_hex(32),
                executionVersion=1, executorVersion=1, models=[], ready=False, sessionControl=1)['ok']
    with tempfile.TemporaryDirectory(prefix='pi-e2e-') as tmp, \
            http.server.ThreadingHTTPServer(('127.0.0.1', 0), Provider) as stub:
        threading.Thread(target=stub.serve_forever, daemon=True).start()
        config = Path(tmp) / '.pi' / 'agent'
        config.mkdir(parents=True)
        provider = dict(baseUrl=f'http://127.0.0.1:{stub.server_port}/v1', api='openai-completions',
                        apiKey='mock-only', models=[dict(id=model, reasoning=False, contextWindow=64000, maxTokens=128)])
        (config/'models.json').write_text(json.dumps({'providers': {'openrouter': provider}}))
        env = dict(HOME=tmp, PATH=os.defpath, LANG='C.UTF-8', REWIRE_PI=pi, REWIRE_NODE=node,
                   REWIRE_CODEX=tmp+'/missing', REWIRE_NAME='PiTest', REWIRE_ENDPOINT=f'127.0.0.1:{port}')
        proc = None

        def start():
            nonlocal proc
            proc = subprocess.Popen([exe, 'run'], env=env, cwd=tmp)
            until(lambda: evaluate("(Rewire nodesForAgent: 'PiTest') notEmpty") == 'true')
            return evaluate("(Rewire nodeForAgent: 'PiTest') mainSession id asString").strip("'")

        def view():
            return send('browse', id=sid)['view']

        def finish():
            v = until(lambda: (v if not (v := view())['control']['busy'] else None), 18)
            assert v['turns'][-1]['answer'] == 'received via Pi', v['turns'][-1]
            return evaluate(f"(Rewire sessionAt: '{sid}') threadId")

        def submit():
            assert send('browse', id=sid, message=dict(binding=view()['binding'],
                        text='isolated test', request=secrets.token_hex(16)))['ok']

        try:
            sid = start()
            until(lambda: view().get('execution'))
            first = view()
            opts = first['execution']['options']
            assert any(m.get('executor') == 'pi' and m['id'] == model for m in opts)
            settings = dict(executor='pi', model=model, effort='off', fast=False)
            changed = send('configure', id=sid, binding=first['binding'], serial=0, settings=settings)
            assert changed.get('ok'), changed.get('reason')
            assert changed['view']['binding'] != first['binding']
            submit()
            thread = finish()
            assert thread.strip("'").startswith("pi:"), thread
            submit()
            assert finish() == thread
            assert prompts[1][1] > prompts[0][1]
            print('PASS Pi, MCP object return, persistent context')
            proc.send_signal(signal.SIGTERM)
            assert proc.wait(timeout=15) == 0
            assert start() == sid
            until(lambda: view().get('execution'))
            submit()
            assert finish() == thread and prompts[2][1] > prompts[1][1]
            print('PASS new agent process, same session ID and context')
            v = view()
            assert send('new-context', id=sid, revision=v['revision'], binding=v['binding'])['ok']
            submit()
            assert finish() != thread and prompts[-1][1] == prompts[0][1]
            print('PASS explicit new context, new Pi session')

            def interrupt(op):
                hold.set()
                n = len(prompts)
                submit()
                until(lambda: len(prompts) > n)
                v = view()
                args = dict(id=sid, binding=v['binding'], controlVersion=v['control']['version'])
                if op == 'cancel-call':
                    args.update(callId=v['control']['currentCall']['id'])
                assert send(op, **args)['ok']
                if op == 'pause':
                    until(lambda: (view()['control']['currentCall'] or {}).get('state') == 'suspended')
                    hold.clear()
                    assert send('resume', id=sid, binding=v['binding'], controlVersion=view()['control']['version'])['ok']
                    finish()
                    assert prompts[-1][0] == prompts[-2][0]
                else:
                    until(lambda: not view()['control']['busy'])
                    hold.clear()
                    assert view()['turns'][-1]['state'] == 'cancelled'
                    assert len(prompts) == n + 1

            interrupt('pause')
            interrupt('cancel-call')
            submit()
            finish()
            print('PASS Pi pause, continued call ID, cancellation and later request')

            proc.terminate()
            assert proc.wait(timeout=15) == 0
            sessions = Path(tmp) / '.local/share/rewire-agent/pi-sessions'
            assert len(list(sessions.rglob('*.jsonl'))) >= 2
            sessions.rename(Path(tmp) / 'unavailable-records')
            count = len(prompts)
            assert start() == sid
            until(lambda: view().get('execution'))
            submit()
            until(lambda: not view()['control']['busy'], 22)
            assert view()['turns'][-1]['state'] == 'failed' and len(prompts) == count
            print('PASS missing Pi session fails without prompting or creating a replacement')
        finally:
            hold.clear()
            if proc and proc.poll() is None:
                proc.terminate()
                try:
                    proc.wait(timeout=9)
                except subprocess.TimeoutExpired:
                    proc.kill()
                    proc.wait()
            stub.shutdown()


if __name__ == '__main__':
    harness['main'](run)

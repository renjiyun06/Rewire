"""Exercise the real Pharo relay, Linux agent, Pi RPC and MCP entirely on loopback.
Usage: python3 -B server/test-pi.py /path/to/rewire-agent
Only the model and the desktop viewer are simulated. No credential or production state.
"""
import base64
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
extras = threading.Event()
tool_seen = threading.Event()
publishing = threading.Event()
published = threading.Event()
markdown = []

# A real stdio MCP peer in the disposable HOME, with no network or model.
echo_mcp = r"""
import json, os, sys
for line in sys.stdin:
    msg = json.loads(line)
    if "id" not in msg:
        continue
    if msg["method"] == "initialize":
        result = dict(protocolVersion="2025-11-25", capabilities=dict(tools={}),
                      serverInfo=dict(name="fixture", version="1"))
    elif msg["method"] == "tools/list":
        result = dict(tools=[dict(name="probe", description="Return the local fixture",
                                  inputSchema=dict(type="object", properties={}))])
    elif msg["method"] == "tools/call":
        assert msg["params"]["name"] == "probe"
        result = dict(content=[dict(type="text", text=os.environ["FIXTURE"])])
    else:
        result = {}
    print(json.dumps(dict(jsonrpc="2.0", id=msg["id"], result=result)), flush=True)
"""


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
        probe = 'mcp__test_local__probe'
        assert (probe in tools) == extras.is_set(), tools
        assert ('mcp__test_web__rewire_eval' in tools) == extras.is_set(), tools
        assert 'AGENTS.md' in json.dumps(messages)
        self.send_response(200)
        self.send_header('Content-Type', 'text/event-stream')
        self.end_headers()
        ident = re.findall(r"Rewire call: ([a-f0-9-]{36})", json.dumps(messages))[-1]
        if messages[-1]["role"] != "tool":
            prompts.append((ident, len(messages)))
        if extras.is_set() and not tool_seen.is_set() and messages[-1]["role"] != "tool":
            call = dict(index=0, id='call_' + secrets.token_hex(6), type='function',
                        function=dict(name=probe, arguments='{}'))
            value = dict(role='assistant', tool_calls=[call])
            stop = 'tool_calls'
        elif messages[-1]["role"] == "tool" and 'local-tool-confirmed' not in str(messages[-1]):
            assert 'true' in str(messages[-1])
            value = dict(role='assistant', content='ack')
            stop = 'stop'
        else:
            if messages[-1]["role"] == "tool":
                tool_seen.set()
            if hold.is_set():
                for _ in range(180):
                    if not hold.is_set():
                        return
                    time.sleep(.05)
                return
            answer = 'received via Pi'
            if publishing.is_set():
                if not published.wait(25):
                    return
                answer = '\n\n'.join(markdown)
            code = "(Rewire call: '" + ident + "') return: '" + answer + "'"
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

    registration = dict(protocol='object-v1', version='0.24.0', machine=secrets.token_hex(32),
                        executionVersion=1, executorVersion=1, models=[], ready=False, sessionControl=1)
    assert send('hello', **registration)['ok']
    with tempfile.TemporaryDirectory(prefix='pi-e2e-') as tmp, \
            http.server.ThreadingHTTPServer(('127.0.0.1', 0), Provider) as stub:
        threading.Thread(target=stub.serve_forever, daemon=True).start()
        local = Path(tmp) / '.config' / 'rewire-agent' / 'mcp.json'
        local.parent.mkdir(parents=True)
        script = Path(tmp) / 'mcp.py'
        script.write_text(echo_mcp)
        local.write_text(json.dumps({"mcpServers": {
            "test-local": dict(command=sys.executable, args=[str(script)], env={"FIXTURE": "local-tool-confirmed"}),
            "test-web": dict(url=f'http://127.0.0.1:{port}/mcp')
        }}))
        extras.set()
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
            # Keep the remote viewer registered across long worker restart tests.
            assert send('hello', **registration)['ok']
            proc = subprocess.Popen([exe, 'run'], env=env, cwd=tmp)
            until(lambda: evaluate("(Rewire nodesForAgent: 'PiTest') notEmpty") == 'true')
            return evaluate("(Rewire nodeForAgent: 'PiTest') mainSession id asString").strip("'")

        def view():
            page = send('browse', id=sid)
            assert page.get('view'), page.get('reason')
            return page['view']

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
            assert tool_seen.is_set()
            print('PASS Pi, extra HTTP and stdio MCP, tool use, object return, persistent context')
            extras.clear()
            local.unlink()
            proc.send_signal(signal.SIGTERM)
            assert proc.wait(timeout=15) == 0
            assert start() == sid
            until(lambda: view().get('execution'))
            submit()
            assert finish() == thread and prompts[2][1] > prompts[1][1]
            pi_file = Path(tmp) / '.local/share/rewire-agent/workspace/.pi/mcp.json'
            assert list(json.loads(pi_file.read_text())['mcpServers']) == ['rewire']
            print('PASS extensions removed on restart, same session ID and context')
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

            # The simulated provider waits while this harness acts as a session
            # creating two files on the isolated node. Only the agent can upload.
            publishing.set()
            n = len(prompts)
            submit()
            until(lambda: len(prompts) > n)
            call = f"| call | call := Rewire call: '{prompts[-1][0]}'. "
            directory = Path(evaluate(call + "call publicationDirectory"))
            assert directory == Path(tmp) / '.local/share/rewire-agent/workspace/rewire-out' / prompts[-1][0]
            directory.mkdir(parents=True)
            fixture = (harness['ROOT'] / 'client/assets/rewire.png').read_bytes()
            originals = {'示例.png': fixture, '结果.dat': bytes(range(256)) * 1900}
            def publication(expression):
                return json.loads(evaluate(call + "STONJSON toString: (call " + expression + ")"))
            for name, content in originals.items():
                (directory/name).write_bytes(content)
                receipt = publication(f"publishFile: call publicationDirectory, '{name}'")
                key = receipt['key']
                until(lambda: publication(f"publication: '{key}'")['state'] != 'pending')
                ready = publication(f"publication: '{key}'")
                assert ready['state'] == 'ready', ready
                markdown.append(ready['markdown'])
            assert markdown[0].startswith('![') and markdown[1].startswith('[')
            published.set()
            until(lambda: not view()['control']['busy'], 16)
            publishing.clear()
            shutil.rmtree(directory)
            turn = view()['turns'][-1]
            assert turn['answer'] == '\n\n'.join(markdown), turn
            assert len(turn['replyFiles']) == 2
            for item in turn['replyFiles']:
                original = send('media', id=sid, asset=item['id'])
                assert base64.b64decode(original['data']) == originals[item['name']]
                if item['name'].endswith('.png'):
                    thumb = send('media', id=sid, asset=item['id'] + '-thumb')
                    preview = base64.b64decode(thumb['data'])
                    assert len(preview) == item['previewSize'] and preview.startswith(b'\x89PNG')
            print('PASS Pi heartbeat upload, thumbnail, remote image and binary after staging cleanup')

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
            published.set()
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

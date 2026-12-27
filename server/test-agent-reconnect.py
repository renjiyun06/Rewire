"""Test catalogue registration and expired uploads in a disposable loopback image."""
from concurrent.futures import ThreadPoolExecutor
from http.client import HTTPConnection
import json
from pathlib import Path
import runpy
import secrets
import sys
import time

harness = runpy.run_path(str(Path(__file__).with_name("test-remote-activity.py")))


def run(port):
    def connect(timeout=8):
        return HTTPConnection("127.0.0.1", port, timeout=timeout)

    def read(conn, status=200):
        res = conn.getresponse()
        body = res.read()
        assert res.status == status, (res.status, body[:120])
        return json.loads(body) if body else None

    def request(body=None, path="/agent", timeout=8):
        conn = connect(timeout)
        try:
            conn.request("POST" if body else "GET", path,
                         json.dumps(body) if body else None, {"Content-Type": "application/json"})
            return read(conn)
        finally:
            conn.close()

    def evaluate(code, timeout=8):
        result = request(dict(jsonrpc="2.0", id=1, method="tools/call",
                              params=dict(name="rewire_eval", arguments=dict(code=code))), "/mcp", timeout)["result"]
        assert not result["isError"], result
        return result["content"][0]["text"]

    for _ in range(150):
        try:
            if request(path="/health")["status"] == "ok":
                break
        except OSError:
            time.sleep(.05)
    else:
        raise RuntimeError("Loopback image not ready")

    server = "((RwMcpServer classPool at: #Active) instVarNamed: 'http')"
    listener = f"({server} serverSocket getOption: 'SO_RCVBUF') second"
    assert int(evaluate(listener)) >= 131072
    # Check inheritance before sending any request body or receiving a per-request hint.
    idle = connect()
    idle.connect()
    peer = idle.sock.getsockname()[1]
    sock = f"({server} connections detect: [:s | s socket remotePort = {peer}]) socket"
    assert int(evaluate(f"({sock} getOption: 'SO_RCVBUF') second")) >= 131072
    print("PASS larger receive window on listener and newly accepted socket", flush=True)

    ident = dict(agent="Reconnecting", machine=secrets.token_hex(32), version="0.24.2",
                 protocol="object-v1", executionVersion=1, executorVersion=1, sessionControl=1,
                 hostVersion=1, activityVersion=1, op="hello")
    first, second = secrets.token_hex(16), secrets.token_hex(16)
    empty = dict(ident, instance=first, ready=False, models=[], piModels=[])
    assert request(empty)["ok"]
    models = [dict(id=f"gpt-model-{i}", efforts=["low", "high"], fast=True) for i in range(9)]
    pi = [dict(id=f"vendor/model-{i}", executor="pi", efforts=["off", "high"], fast=False)
          for i in range(403)]
    full = dict(empty, ready=True, models=models, piModels=pi)

    def encode(packet):
        return json.dumps(packet, separators=(",", ":")).encode()

    # Match the 43,034-byte request observed on the LAN, without any real model IDs.
    extra, remainder = divmod(43034 - len(encode(full)), len(pi))
    assert extra >= 0
    for index, item in enumerate(pi):
        item["id"] += "x" * (extra + int(index < remainder))
    assert len(encode(full)) == 43034

    def hold_last_segment(packet):
        data = encode(packet).ljust(43034)
        assert len(data) == 43034
        conn = connect()
        conn.putrequest("POST", "/agent")
        conn.putheader("Content-Type", "application/json")
        conn.putheader("Content-Length", len(data))
        conn.putheader("X-Rewire-Body-Started", "invalid-client-value")
        conn.endheaders()
        conn.send(data[:-1318])
        return conn, data[-1318:]

    headers = {"Content-Type": "application/json", "X-Rewire-Body-Started": "0"}
    idle.request("POST", "/agent", encode(full), headers)
    assert read(idle)["ok"]
    assert request(dict(agent=ident["agent"], instance=first, op="leave"))["ok"]
    assert request(empty)["ok"]
    print("PASS 43,034-byte registration with 412 models and ignored client timestamp", flush=True)

    late, tail = hold_last_segment(full)
    # Longer non-registration operations such as message uploads must still work.
    other, end = hold_last_segment(dict(agent=ident["agent"], instance=first, op="browse"))
    time.sleep(8.3)
    other.send(end)
    assert read(other)["ok"]
    other.close()
    assert request(dict(agent=ident["agent"], instance=first, op="leave"))["ok"]
    late.send(tail)
    read(late, 408)
    late.close()
    assert request(dict(empty, instance=second))["ok"]
    idle.request("POST", "/agent", encode(dict(full, instance=second)), headers)
    assert read(idle)["ok"]
    idle.close()
    print("PASS late hello cannot reclaim a departed node, slow browse and subsequent registration work")

    if "--with-package" in sys.argv:
        # Publish only to the disposable image. The real archive is read-only.
        root = harness["ROOT"]
        release = json.loads((root / "agent/lan.json").read_text())["download"]
        code = f"""| root |
        (Smalltalk imageDirectory parent basename = 'sandbox' and: [
            RwMcpServer bindingAddress = #[127 0 0 1] ]) ifFalse: [ self error: 'Sandbox only' ].
        root := '{str(root).replace("'", "''")}' asFileReference.
        (Smalltalk compiler evaluate: (root / 'server' / 'publish-agent.st') contents) value: root"""
        with ThreadPoolExecutor(max_workers=1) as pool:
            task = pool.submit(evaluate, code, 50)
            time.sleep(.5)
            for _ in range(2):
                assert request(path="/health")["status"] == "ok"
                start = time.monotonic()
                result = request(dict(agent=ident["agent"], instance=second, op="take"))
                duration = time.monotonic() - start
                assert result["ok"] and duration < 8, (result, duration)
                print(f"PASS agent poll during publishing in {duration:.3f}s", flush=True)
            assert release["sha256"] in task.result()
        assert evaluate("RwAgentExecutable version") == release["version"]
        assert evaluate("RwAgentExecutable digest") == release["sha256"]
        print("PASS verified archive published only in sandbox")


if __name__ == "__main__":
    harness["main"](run)

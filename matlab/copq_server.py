"""COPQ website server for macOS / Linux (same protocol as copq_server.ps1).
Started automatically by COPQ_Website.m when MATLAB is not on Windows."""
import http.server
import os
import sys
import time
import uuid

port, root, queue = int(sys.argv[1]), sys.argv[2], sys.argv[3]
with open(os.path.join(root, "index.html"), "rb") as f:
    PAGE = f.read()


class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a):
        pass

    def send(self, code, ctype, data):
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        p = self.path.split("?")[0]
        if p in ("/", "/index.html"):
            self.send(200, "text/html; charset=utf-8", PAGE)
        elif p == "/api/health":
            self.send(200, "application/json; charset=utf-8", b'{"ok":true}')
        else:
            self.send(404, "text/plain", b"Not found")

    def do_POST(self):
        if self.path.split("?")[0] != "/api/copq":
            return self.send(404, "text/plain", b"Not found")
        body = self.rfile.read(int(self.headers.get("Content-Length", 0)))
        rid = uuid.uuid4().hex
        tmp = os.path.join(queue, f"req_{rid}.tmp")
        with open(tmp, "wb") as f:
            f.write(body)
        os.replace(tmp, os.path.join(queue, f"req_{rid}.json"))
        out = os.path.join(queue, f"res_{rid}.json")
        t0 = time.time()
        while not os.path.exists(out) and time.time() - t0 < 180:
            time.sleep(0.1)
        if os.path.exists(out):
            with open(out, "rb") as f:
                data = f.read()
            os.remove(out)
        else:
            data = b'{"ok":false,"error":"The analysis service did not answer. Please try again."}'
        self.send(200, "application/json; charset=utf-8", data)


try:
    srv = http.server.HTTPServer(("127.0.0.1", port), H)
except OSError as e:
    with open(os.path.join(queue, "server.err"), "w") as f:
        f.write(str(e))
    sys.exit(1)
with open(os.path.join(queue, "server.pid"), "w") as f:
    f.write(str(os.getpid()))
srv.serve_forever()

"""Receives the world export from Roblox Studio (export_world.luau) and writes each POST body to a file.

    python -I receive_export.py <out_dir> [port]        (default port 35111, bound to 127.0.0.1 only)

Studio posts to http://127.0.0.1:<port>/?name=<file>.json; the name is reduced to a plain file name, so nothing is
written outside <out_dir>. Stop it with Ctrl+C (or by stopping the process) when the export has finished.
Status: run 2026-12-01 (the export of DigForAnimals_World.rbxl as saved 2026-11-30 15:31).
"""
import http.server
import os
import sys
import urllib.parse

OUT = os.path.abspath(sys.argv[1])
PORT = int(sys.argv[2]) if len(sys.argv) > 2 else 35111
os.makedirs(OUT, exist_ok=True)


class Handler(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        query = urllib.parse.parse_qs(urllib.parse.urlparse(self.path).query)
        name = os.path.basename(query.get("name", ["unnamed.json"])[0]) or "unnamed.json"
        length = int(self.headers.get("Content-Length", "0"))
        body = self.rfile.read(length)
        with open(os.path.join(OUT, name), "wb") as f:
            f.write(body)
        print(f"wrote {name}: {len(body)} bytes", flush=True)
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.end_headers()
        self.wfile.write(b"ok")

    def log_message(self, *args):
        pass


print(f"receiving on 127.0.0.1:{PORT} into {OUT}", flush=True)
http.server.HTTPServer(("127.0.0.1", PORT), Handler).serve_forever()

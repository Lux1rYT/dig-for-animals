"""A one-file receiver for JSON that Studio posts (HttpService:PostAsync), bound to this PC only.

  py receive_json.py [port]        POST http://127.0.0.1:<port>/save/<name>.json  ->  writes <name>.json beside this file

Only names made of letters, digits, _ and - are taken, and only .json. Stop it with Ctrl+C when the export is done.
"""
import os
import re
import sys
import json
from http.server import BaseHTTPRequestHandler, HTTPServer

HERE = os.path.dirname(os.path.abspath(__file__))


class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        m = re.fullmatch(r'/save/([A-Za-z0-9_-]+)\.json', self.path)
        if not m:
            self.send_response(404); self.end_headers(); return
        body = self.rfile.read(int(self.headers.get('Content-Length', '0')))
        try:
            data = json.loads(body)
        except ValueError:
            self.send_response(400); self.end_headers(); return
        path = os.path.join(HERE, m.group(1) + '.json')
        with open(path, 'w', encoding='utf8') as fh:
            json.dump(data, fh, indent=1, sort_keys=True)
        self.send_response(200); self.end_headers(); self.wfile.write(b'saved')
        print('saved', path, len(body), 'bytes', flush=True)

    def log_message(self, *args):
        pass


if __name__ == '__main__':
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8793
    HTTPServer(('127.0.0.1', port), Handler).serve_forever()

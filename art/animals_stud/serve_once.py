"""Serve a folder on 127.0.0.1 for a short time, then stop by itself (for pulling files into an open, unpublished
Studio place with HttpService:GetAsync). py serve_once.py <folder> <port> <seconds>"""
import http.server, socketserver, sys, threading, os
os.chdir(sys.argv[1]); port = int(sys.argv[2]); secs = float(sys.argv[3])
class Quiet(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
socketserver.TCPServer.allow_reuse_address = True
httpd = socketserver.TCPServer(('127.0.0.1', port), Quiet)
threading.Timer(secs, httpd.shutdown).start()
print('SERVING', os.getcwd(), port, secs, flush=True)
httpd.serve_forever()
print('STOPPED', flush=True)

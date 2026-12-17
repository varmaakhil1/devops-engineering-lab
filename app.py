"""Disposable lab only. Faults can be set only at process startup."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import os, threading, time, socket
mode=os.getenv("FAULT","normal")
lock=threading.Lock()
hits=errors=0
seconds=0.0
def burn():
    while True:
        sum(range(8000))
class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        global hits, errors, seconds
        start=time.monotonic()
        status=200
        data="ok"
        if self.path=="/metrics":
            with lock:
                data=f"lab_requests_total {hits}\nlab_errors_total {errors}\nlab_seconds_total {seconds}\n"
        elif self.path=="/ready":
            status=503 if mode=="unready" else 200
        elif self.path=="/":
            if mode=="slow":
                time.sleep(.35)
                status=503
            if mode=="dependency":
                try:
                    with socket.create_connection(("127.0.0.1",1),timeout=.2):
                        pass
                except OSError:
                    status=502
            with lock:
                hits+=1
                errors+=int(status>=500)
                seconds+=time.monotonic()-start
        elif self.path!="/live":
            status=404
        if status!=200:
            data="unavailable"
        self.send_response(status)
        self.send_header("Content-Type","text/plain; version=0.0.4")
        self.end_headers()
        self.wfile.write(data.encode())
    def log_message(self,*args):
        pass
if __name__=="__main__":
    if mode=="crash":
        raise SystemExit("intentional lab crash")
    if mode=="memory":
        block=bytearray(96*1024*1024)
    if mode=="cpu":
        threading.Thread(target=burn,daemon=True).start()
    ThreadingHTTPServer((os.getenv("BIND","127.0.0.1"),8080),Handler).serve_forever()

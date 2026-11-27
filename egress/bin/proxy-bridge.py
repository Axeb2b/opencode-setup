#!/usr/bin/env python3
# Local HTTP CONNECT proxy for opencode model egress.
# The upstream EXIT is chosen PER CONNECTION from /root/egress.json
#   {"active": <index>, "exits": [{"name":..,"kind":"socks5"|"direct","host":..,"port":..}, ...]}
# so rotating the exit IP needs no daemon restart and no bridge restart.
import socketserver, socket, socks, threading, json
from urllib.parse import urlsplit

POOL = '/root/egress.json'
PORT = 8898
FALLBACK = {'kind': 'socks5', 'host': '127.0.0.1', 'port': 1080}


def active_exit():
    try:
        with open(POOL) as f:
            d = json.load(f)
        ex = d['exits'][int(d.get('active', 0)) % len(d['exits'])]
        if ex.get('kind') not in ('socks5', 'direct'):
            return FALLBACK
        return ex
    except Exception:
        return FALLBACK


def dial(host, port):
    ex = active_exit()
    if ex.get('kind') == 'direct':
        return socket.create_connection((host, port), timeout=20)
    s = socks.socksocket()
    s.set_proxy(socks.SOCKS5, ex.get('host', '127.0.0.1'), int(ex.get('port', 1080)))
    s.settimeout(20)
    s.connect((host, port))
    return s


class H(socketserver.BaseRequestHandler):
    def handle(self):
        c = self.request; buf = b''
        while b'\r\n\r\n' not in buf:
            d = c.recv(4096)
            if not d: return
            buf += d
        head, _, rest = buf.partition(b'\r\n\r\n')
        lines = head.split(b'\r\n'); parts = lines[0].split()
        if len(parts) < 3: return
        method, target, ver = parts[0].decode(), parts[1].decode(), parts[2].decode()
        hdrs = [l for l in lines[1:] if not l.lower().startswith(b'proxy-connection')]
        if method.upper() == 'CONNECT':
            host, _, port = target.partition(':'); port = int(port or 443)
            try: up = dial(host, port)
            except Exception: c.sendall(b'HTTP/1.1 502 Bad Gateway\r\n\r\n'); return
            c.sendall(b'HTTP/1.1 200 Connection established\r\n\r\n')
        else:
            u = urlsplit(target); host, port = u.hostname, u.port or 80
            path = (u.path or '/') + (('?' + u.query) if u.query else '')
            try: up = dial(host, port)
            except Exception: c.sendall(b'HTTP/1.1 502 Bad Gateway\r\n\r\n'); return
            up.sendall(f"{method} {path} {ver}\r\n".encode() + b'\r\n'.join(hdrs) + b'\r\n\r\n' + rest)

        def pump(a, b):
            try:
                while True:
                    d = a.recv(65536)
                    if not d: break
                    b.sendall(d)
            except Exception: pass
            try: b.shutdown(socket.SHUT_WR)
            except Exception: pass

        t = threading.Thread(target=pump, args=(c, up), daemon=True); t.start(); pump(up, c); t.join()


class S(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


S(('127.0.0.1', PORT), H).serve_forever()

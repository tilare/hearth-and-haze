# hub.py <folder> <file for the port>: behaves like the releases of GitHub, on this computer only. <folder>/v1.1.0/... ; the newest is named in
# <folder>/newest. If <folder>/cut exists, every answer breaks off after as many bytes as it says. What was asked goes into <folder>/asked.txt.
import sys, os, re, http.server
base, note = sys.argv[1:3]
class Hub(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        p = self.path; m = re.fullmatch(r'/releases/(latest/download|download/v([\d.]+))/([\w.]+)', p)
        if m:
            v = m[2] or open(os.path.join(base, 'newest')).read().strip()
            self.send_response(302); self.send_header('Location', 'http://%s/blob/v%s/%s?signed=yes&x=%%20' % (self.headers['Host'], v, m[3])); self.send_header('Content-Length', '0'); self.end_headers(); return
        m = re.fullmatch(r'/blob/(v[\d.]+/[\w.]+)\?signed=yes&x=%20', p); f = m and os.path.join(base, m[1])
        if not f or not os.path.isfile(f): self.send_response(404); self.send_header('Content-Length', '0'); self.end_headers(); return
        size = os.path.getsize(f); a, b = 0, size - 1; r = re.fullmatch(r'bytes=(\d+)-(\d+)', self.headers.get('Range', ''))
        if r: a, b = int(r[1]), min(int(r[2]), size - 1)
        self.send_response(206 if r else 200); self.send_header('Content-Length', str(b - a + 1)); self.end_headers()
        cut = os.path.join(base, 'cut'); left = b - a + 1
        if os.path.exists(cut) and f.endswith('blocks.bin'): left = min(left, int(open(cut).read()))
        with open(os.path.join(base, 'asked.txt'), 'a') as log: log.write('%s %d\n' % (m[1], left))
        with open(f, 'rb') as s:
            s.seek(a)
            while left > 0: d = s.read(min(left, 1 << 18)); self.wfile.write(d); left -= len(d)
        self.close_connection = True
server = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Hub); open(note, 'w').write(str(server.server_port)); server.serve_forever()

# blocks.py <folder of the game> <notes folder> <version> <out folder> [previous manifest]
# Writes what the public launcher downloads (39 in TECHNICAL.md): blocks.bin with every piece the release before did not
# have, manifest.json, which says of which pieces each file is made and in which release each piece lies, and the tiny
# latest.json, which the launcher asks for first.
import sys, os, json, hashlib, struct, zlib, re, datetime
FORMAT = 1; PIECE = 1 << 20; LIMIT = 2 * 1024 ** 3 - 1

def cuts(path):
    """Where a file is cut. Godot's packs at every file inside, so that a change moves nothing else; others evenly."""
    size = os.path.getsize(path); at = {0, size}
    with open(path, 'rb') as f:
        head = f.read(40)
        if head[:4] == b'GDPC':
            version = struct.unpack('<I', head[4:8])[0]
            if version not in (3, 4): sys.exit('%s: pack format %d is unknown' % (path, version))
            base, index = struct.unpack('<2Q', head[24:40]); f.seek(index); at.add(index)
            for _ in range(struct.unpack('<I', f.read(4))[0]):
                f.seek(struct.unpack('<I', f.read(4))[0], 1); at.add(base + struct.unpack('<Q', f.read(8))[0]); f.seek(28, 1)
    at = sorted(at); out = []
    for a, b in zip(at, at[1:]): out += list(range(a, b, PIECE))
    return out + [size]

def version_key(v): return [int(n) for n in v.split('.')]

def read_notes(folder, version):
    """<version>.md, written like a commit message: a title, then "- " lines under Added:, Changed:, Fixed:, Removed:."""
    out = []
    for name in sorted((n for n in os.listdir(folder) if re.fullmatch(r'\d+\.\d+\.\d+\.md', n)), key=lambda n: version_key(n[:-3]), reverse=True):
        v = name[:-3]
        if version_key(v) > version_key(version): continue
        text = open(os.path.join(folder, name), encoding='utf8').read().strip().split('\n')
        date = re.fullmatch(r'Date: (\d{4}-\d\d-\d\d)', text[1]) if len(text) > 1 else None
        if not date: sys.exit(name + ': the second line has to be "Date: 2027-01-31"')
        low = '\n'.join(text).lower()
        for secret in ('mice', 'mouse', 'club', 'bouncer', 'odd cap', 'great tree', 'bliss', 'whale'):
            if secret in low: sys.exit('%s gives away a secret: "%s"' % (name, secret))
        when = datetime.datetime.fromisoformat(date[1] + 'T12:00:00+00:00').timestamp()
        out.append({'version': v, 'title': text[0], 'when': int(when), 'body': '\n'.join(text[2:]).strip()})
    if not out or out[0]['version'] != version: sys.exit('no notes: %s.md is missing in %s' % (version, folder))
    return out

def make(src, notes, version, out, previous=None):
    old = json.load(open(previous, encoding='utf8')) if previous else {'packs': [], 'blocks': {}}
    if previous and version_key(version) <= version_key(old['version']): sys.exit('%s is not newer than %s' % (version, old['version']))
    packs = old['packs'] + [version]; files = {}; blocks = {}; at = 0; fresh = 0; os.makedirs(out, exist_ok=True)
    news = read_notes(notes, version)
    with open(os.path.join(out, 'blocks.bin'), 'wb') as pack:
        for d, ds, fs in os.walk(src):
            ds.sort()
            for n in sorted(fs):
                p = os.path.join(d, n); r = os.path.relpath(p, src).replace('\\', '/')
                if re.search(r'(^|/)nvidia/|nvngx|(^|/)sl\.[^/]*dll$|override\.cfg|/~|\.log$', r): sys.exit(r + ' must not be shared: start from a fresh export')
                whole = hashlib.sha256(); mine = []; at_file = cuts(p)
                with open(p, 'rb') as f:
                    for a, b in zip(at_file, at_file[1:]):
                        data = f.read(b - a); whole.update(data); h = hashlib.sha256(data).hexdigest()[:32]; mine.append(h)
                        if h in blocks: continue
                        if h in old['blocks']: blocks[h] = old['blocks'][h]; continue
                        small = zlib.compress(data, 9); pack.write(small); blocks[h] = [len(packs) - 1, at, len(small), len(data)]; at += len(small); fresh += 1
                files[r] = {'size': os.path.getsize(p), 'sha256': whole.hexdigest(), 'blocks': mine}
    if at > LIMIT: sys.exit('blocks.bin is too large for GitHub')
    if at == 0: open(os.path.join(out, 'blocks.bin'), 'wb').write(b'\0')
    json.dump({'format': FORMAT, 'version': version, 'packs': packs, 'files': files, 'blocks': blocks, 'notes': news},
              open(os.path.join(out, 'manifest.json'), 'w', encoding='utf8'), separators=(',', ':'), ensure_ascii=False)
    manifest = open(os.path.join(out, 'manifest.json'), 'rb').read()
    json.dump({'format': FORMAT, 'version': version, 'sha256': hashlib.sha256(manifest).hexdigest()}, open(os.path.join(out, 'latest.json'), 'w'))
    print('%s: %d files, %d pieces, %d of them new: %.1f MB to download, %.1f MB on disk, manifest %.0f KB' % (version, len(files), len(blocks), fresh,
          at / 1e6, sum(f['size'] for f in files.values()) / 1e6, os.path.getsize(os.path.join(out, 'manifest.json')) / 1e3))

if __name__ == '__main__': make(*sys.argv[1:6])

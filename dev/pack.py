# pack.py <folder> <zip>: packs a folder, and refuses if anything in it names this computer's user
import sys, os, zipfile, getpass
src, out = sys.argv[1:3]; me = getpass.getuser().lower().encode(); bad = []; n = 0; longest = ''
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED, compresslevel=6) as z:
    for d, ds, fs in os.walk(src):
        ds.sort()
        if not ds and not fs: z.write(d, os.path.relpath(d, src) + '/')
        for f in sorted(fs):
            p = os.path.join(d, f); r = os.path.relpath(p, src).replace('\\', '/'); longest = max(longest, r, key=len)
            if '/tools/' not in r and '/addons/' not in r:
                b = open(p, 'rb').read().lower()
                if b'users/' + me in b or b'users\\' + me in b or me + b'@' in b or me + b'yoder' in b: bad.append(r)
            z.write(p, r); n += 1
print(n, 'files,', round(os.path.getsize(out) / 1e6), 'MB, longest path', len(longest), longest)
if bad: os.remove(out); sys.exit('names this computer, not packed: ' + ', '.join(bad))

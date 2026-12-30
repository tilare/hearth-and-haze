# public.sh: tests of the public launcher (builds.gd, web.gd) against a server on this computer that behaves like GitHub, with small made-up versions of a game.
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; O=t_public.txt; D=isolated/public; rm -rf $D; mkdir -p $D/save $D/hub $D/notes
python - $D <<'P'
import sys, os, random, shutil
d = sys.argv[1]; r = random.Random(4)
def put(v, f, b): p = os.path.join(d, 'src', v, f); os.makedirs(os.path.dirname(p), exist_ok=True); open(p, 'wb').write(b)
big = r.randbytes(3500000); lib = r.randbytes(700000); text = b'the same words again ' * 40000
E = 'game/Hearth & Haze.exe'
put('1.1.0', E, b'one'); put('1.1.0', 'game/big.pck', big); put('1.1.0', 'game/lib.dll', lib); put('1.1.0', 'game/old/gone.txt', b'gone'); put('1.1.0', 'Launcher.exe', b'L1'); put('1.1.0', 'game/empty.txt', b'')
two = big[:1200000] + b'changed' + big[1200007:]
put('1.1.1', E, b'two'); put('1.1.1', 'game/big.pck', two); put('1.1.1', 'game/lib.dll', lib); put('1.1.1', 'Launcher.exe', b'L1'); put('1.1.1', 'game/empty.txt', b''); put('1.1.1', 'game/new/copy of lib.dll', lib)
put('1.2.0', E, b'three'); put('1.2.0', 'game/big.pck', two + text); put('1.2.0', 'game/lib.dll', lib); put('1.2.0', 'Launcher.exe', b'L2'); put('1.2.0', 'game/empty.txt', b'')
for v in ('1.1.0', '1.1.1', '1.2.0'): open(os.path.join(d, 'notes', v + '.md'), 'w').write('Title %s\nDate: 2027-01-05\n\nFixed:\n- A line of %s\n' % (v, v))
sys.path.insert(0, '.'); import blocks; p = None
for v in ('1.1.0', '1.1.1', '1.2.0'): o = os.path.join(d, 'hub', 'v' + v); blocks.make(os.path.join(d, 'src', v), os.path.join(d, 'notes'), v, o, p); p = os.path.join(o, 'manifest.json')
# what must never be packed
put('bad', 'game/nvidia/nvngx_dlss.dll', b'x')
try: blocks.make(os.path.join(d, 'src', 'bad'), os.path.join(d, 'notes'), '1.2.0', os.path.join(d, 'bad')); print('FAIL packs NVIDIA files')
except SystemExit as e: print('PASS refuses NVIDIA files' if 'nvidia' in str(e) else 'FAIL ' + str(e))
P
python hub.py $D/hub $D/port & hub=$!; for i in $(seq 50); do [ -s $D/port ] && break; sleep .1; done
APPDATA="$W/$D/save" timeout 170 "$G" --headless --audio-driver Dummy --path "${W%/dev}/launcher" -s "$W/public103.gd" -- "$W/$D" "$(cat $D/port)" > $O 2>&1; kill $hub 2>/dev/null
echo "[public] pass $(grep -c ^PASS $O) $(grep FAILS $O)"; grep -E "^FAIL |SCRIPT ERROR|Parse Error" -A2 $O | grep -vE "^PASS|^--" | head -20
grep -q "FAILS 0" $O

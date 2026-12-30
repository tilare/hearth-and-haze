# export.sh [folder]: the game as players get it, without source or engine, into "../Hearth & Haze Builds/<version>/" (or
# the folder named). Replaces only a folder it made itself. Refuses NVIDIA's files, dev tools and names of this computer.
cd "$(dirname "$0")" || exit 1; . ./where.sh; HERE=$(cd .. && pwd); V=$(sed -n 's/^config\/version="\(.*\)"/\1/p' ../project.godot)
B="${1:-$HERE/../Hearth & Haze Builds/$V}"; N="Hearth & Haze"
[ -n "$V" ] || { echo "no version in project.godot"; exit 1; }
[ -e "$B" ] && [ ! -f "$B/$N.pck" ] && { echo "$B is there already and is no export"; exit 1; }
rm -rf "$B"; mkdir -p "$B/licenses"; B=$(cd "$B" && pwd -W)
"$G" --headless --audio-driver Dummy --path "$(cd .. && pwd -W)" --export-release "Windows Desktop" "$B/$N.exe" > export.txt 2>&1 || { tail -20 export.txt; exit 1; }
grep -E "SCRIPT ERROR|Parse Error|^ERROR|WARNING.*icon" export.txt
[ -f "$B/$N.pck" ] || { echo "nothing was exported"; exit 1; }
cp ../ASSETS.md "$B/licenses/"; cp ../assets/fonts/im_fell_english/OFL.txt "$B/licenses/im_fell_english.txt"
cp ../assets/audio/effects/kenney_rpg_audio/License.txt "$B/licenses/kenney_rpg_audio.txt"
for a in discord_rich_presence:LICENSE godotsteam:LICENSE.md godot_cef:LICENSE latency_upscaling:LICENSE latency_upscaling:THIRD_PARTY_NOTICES.md; do cp "../addons/${a%:*}/${a#*:}" "$B/licenses/${a%:*}_$(basename "${a#*:}" .md).txt"; done
P="$HERE/../Hearth & Haze Builds/parts"; cp "$P/godot_license.txt" "$P/godot_copyright.txt" "$B/licenses/"
python - "$B" <<'P'
import sys, os, getpass, re
b = sys.argv[1]; me = getpass.getuser().lower().encode(); bad = []; total = 0
for d, _, fs in os.walk(b):
    for f in fs:
        p = os.path.join(d, f); total += os.path.getsize(p); r = os.path.relpath(p, b)
        if re.search(r'nvngx|^nvidia|(^|\\)sl\..*dll|~', r): bad.append(r + ' (must not be shared)')
        if f.endswith('.pck'):
            s = open(p, 'rb').read(); low = s.lower()
            for w in (b'users/' + me, b'users\\' + me, me + b'@', b'licence_acceptance.json\0', b'res://dev/'):
                if w in low: bad.append('%s contains %r' % (r, w))
print(round(total / 1e6), 'MB in', b)
if bad: sys.exit('LOOK AT: ' + ', '.join(bad))
P

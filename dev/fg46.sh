# Frame Generation as somebody has it who saved it: fg46.sh <times> <start46|pace46|live46|gen44 ...>
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; n=$1; shift; d="isolated/st46/Godot/app_userdata/Hearth & Haze"; good=0
for i in $(seq $n); do mkdir -p "$d"; printf '[video]\nquality=1\nupscaler=2\nframe_generation=true\nupscale_quality=1\n' > "$d/settings.cfg"
SIZE=${SIZE:-1920x1080} APPDATA="$W/isolated/st46" timeout ${RUN_TIMEOUT:-90} "$G" --audio-driver Dummy --path "${W%/dev}" --windowed -s "$W/shot44.gd" -- "$@" > st46.txt 2>&1 </dev/null; c=$?; echo "$i exit $c"; grep -E "^(RUN|PACE|ODD|MODE|SWITCHED|GEN)|SCRIPT ERROR|DEVICE_LOST|WARNING: L" st46.txt
[ $c = 0 ] && grep -q "RUN active.*film true" st46.txt && good=$((good+1)); done; [ $n -gt 1 ] && echo "GOOD $good"

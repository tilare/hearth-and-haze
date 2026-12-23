# Any windowed dev script, never audible: run.sh perf8 [arguments]. Scripts named meter* or rip
# need the real audio driver, so their save folder starts with Master at 0.
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; f=$1; shift
D="isolated/run_$f/Godot/app_userdata/Hearth & Haze"; mkdir -p "$D"; printf '[audio]\n\nMaster=0.0\n' > "$D/settings.cfg"
case $f in meter*|rip) a="";; *) a="--audio-driver Dummy";; esac
case $f in perf*) r=2560x1440;; *) r=640x360;; esac
APPDATA="$W/isolated/run_$f" timeout ${RUN_TIMEOUT:-100} "$G" $a --path "${W%/dev}" --windowed --resolution $r -s "$W/$f.gd" -- "$@" 2>&1 | grep -vE "static string|string_name.cpp|^Godot|^Vulkan|^$"

# A start on a card that knows nothing, with FSR 2 and Max Beauty: cold121.sh <layers 3 to 12, another one each time> <phases, see perf121.gd> [upscaler]
# The driver keeps what it built, so the shaders have to differ from everything before; 8 is the real value. "warm" keeps what is there.
cd "$(dirname "$0")/.." || exit 1; W=$(pwd -W); . dev/where.sh; D="dev/isolated/run_cold/Godot/app_userdata/Hearth & Haze"
[ "$1" = warm ] || { rm -rf dev/isolated/run_cold; printf "[rendering]\n\nreflections/sky_reflections/roughness_layers=$1\n" > override.cfg; echo "$1" > dev/isolated/layers; }
[ "$1" = warm ] && printf "[rendering]\n\nreflections/sky_reflections/roughness_layers=$(cat dev/isolated/layers 2>/dev/null || echo 8)\n" > override.cfg
trap 'rm -f override.cfg' EXIT
mkdir -p "$D"; printf '[video]\n\nquality=1\nupscaler=%s\nupscale_quality=1\n\n[graphics]\n\nantialiasing=3\nshadows=3\nbounce=3\ncorners=2\nreflections=true\nhaze=3\nsmoke=3\nmirror=1\n\n[audio]\n\nMaster=0.0\n\n[comfort]\n\ndiscord=false\n' "${3:-1}" > "$D/settings.cfg"
APPDATA="$W/dev/isolated/run_cold" timeout ${RUN_TIMEOUT:-300} "$G" --audio-driver Dummy --path "$W" --windowed --resolution 2560x1440 -s "$W/dev/${SCRIPT:-perf121}.gd" -- own 0 "$2" 2>&1 | bash dev/clean121.sh | grep -vE "Unreferenced static|at: unref|RID alloc|^Godot|^Vulkan|^$"

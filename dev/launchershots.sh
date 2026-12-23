# launchershots.sh: pictures of the launcher into isolated/launchershots, off the screen and silent.
# Needs the small repositories of launcher.sh. The real project is only read.
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; mkdir -p isolated/launchershots; export SHOTS="$W/isolated/launchershots" APPDATA="$W/isolated/launchershots/save"
go(){ timeout 90 "$G" --audio-driver Dummy --path "${W%/dev}/launcher" --position -5000,200 -s "$W/launchershot41.gd" -- "$@" 2>&1 | grep -E "LOOK|ERROR|WARN|  at:"; }
# launchershots.sh <time> [--all] [folder of a small repository]
if [ -n "$3" ]; then go --time "$1" $2 --root "$3"; else go --time "${1:-sunset}" $2; fi

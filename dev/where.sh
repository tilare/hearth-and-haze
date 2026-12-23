# Read by every script here: where the programs are on this computer.
# Other places go into local.sh beside this file (not shared), for example:
#   GODOT="D:/Godot/Godot_v4.8-stable_win64_console.exe"
#   BLENDER="C:/Program Files/Blender Foundation/Blender 5.3/blender.exe"
_dev=$(dirname "${BASH_SOURCE[0]}")
[ -f "$_dev/local.sh" ] && . "$_dev/local.sh"
# a downloaded release brings its own Godot and Git
_own="$(cd "$_dev/.." && pwd -W)/tools"; [ -z "$GODOT" ] && [ -f "$_own/godot/Godot_v4.8-stable_win64_console.exe" ] && GODOT="$_own/godot/Godot_v4.8-stable_win64_console.exe"
export GODOT="${GODOT:-F:/Godot/Godot_v4.8-stable_win64_console.exe}"
export BLENDER="${BLENDER:-D:/Blender 5.3/blender.exe}"
G=$GODOT
mkdir -p "$_dev/isolated" "$_dev/props33/out" "$_dev/props36/out" "$_dev/props36/out_slim"

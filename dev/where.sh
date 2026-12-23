# Read by every script here: where the programs are on this computer.
# Other places go into local.sh beside this file (not shared), for example:
#   GODOT="D:/Godot/Godot_v4.8-stable_win64_console.exe"
#   BLENDER="C:/Program Files/Blender Foundation/Blender 5.3/blender.exe"
#   BPY="C:/venv/Scripts/python.exe"
_dev=$(dirname "${BASH_SOURCE[0]}")
[ -f "$_dev/local.sh" ] && . "$_dev/local.sh"
export GODOT="${GODOT:-F:/Godot/Godot_v4.8-stable_win64_console.exe}"
export BLENDER="${BLENDER:-D:/Blender 5.3/blender.exe}"
[ -n "$BPY" ] && export BPY
G=$GODOT
mkdir -p "$_dev/isolated" "$_dev/props33/out" "$_dev/props36/out" "$_dev/props36/out_slim"

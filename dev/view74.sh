# Models alone in even light, see view74.gd
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; rm -f isolated/v74_*.png; mkdir -p isolated/build; c=$1; shift
APPDATA="$W/isolated/build" timeout 100 "$G" --audio-driver Dummy --path "${W%/dev}" --windowed --resolution 640x640 --position -5000,200 -s "$W/view74.gd" -- "$@" 2>&1 | grep -vE "VulkanHook|godot-rust|NVIDIA|^Godot|^Vulkan|^$"
python - $c <<'P'
import glob,sys; from PIL import Image; f=sorted(glob.glob('isolated/v74_*.png')); c=int(sys.argv[1]); w=480; im=Image.new('RGB',(w*c,w*((len(f)+c-1)//c)))
for i,x in enumerate(f): im.paste(Image.open(x).convert('RGB').resize((w,w)),(i%c*w,i//c*w))
im.save('a.jpg',quality=88)
P

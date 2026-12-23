# Builds the smoke materials and photographs every shape: smoke.sh [time]. Sheets a.jpg and b.jpg.
cd "$(dirname "$0")" || exit 1; T=${1:-sunset}
bash build12.sh smoke12 | grep -E "ERROR|error" -A2; for s in "puff ring" "leapfrog ship" "jellyfish dragon"; do echo "smokes $T $s"; done | bash shots.sh | grep -E "SCRIPT|SHADER" -A3
s=sm_${T}; python sheet.py a.jpg 5 ${s}_{puff,ring,leapfrog,ship,jellyfish,dragon}_{0,1,2,3,4}
python crop.py b.jpg 4 ${s}_puff_0:35:17:30 ${s}_puff_1:35:12:30 ${s}_ring_1:35:12:30 ${s}_leapfrog_1:32:10:36 ${s}_leapfrog_3:36:10:26 ${s}_ship_1:28:3:42 ${s}_ship_3:48:6:30 ${s}_ship_4:42:4:30 ${s}_jellyfish_1:32:6:36 ${s}_jellyfish_2:36:0:30 ${s}_dragon_2:0:8:36 ${s}_dragon_3:8:0:56

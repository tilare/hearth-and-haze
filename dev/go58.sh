# go58.sh: the pictures of the second round of faults on two sheets, a.jpg and b.jpg
cd "$(dirname "$0")"; rm -f s9_*; printf 'faults58 day\nseat58 Panel Armchair Hammock\nseat58 Night Armchair Stool\n' | SHOT=shot58 SIZE=1000x1000 bash snap.sh | grep -v NVIDIA
python sq.py a.jpg 6 420 a_neck1 a_neck2 a_neck3 a_side1 a_side2 a_side3 a_side4 a_arm1 a_arm2 a_warm0 a_warm1 a_warm2 a_hat0 a_hat1 a_hat2 a_hat3 a_warm3
python sq.py b.jpg 6 420 s_Armchair_Panel_1 s_Armchair_Panel_2 s_Armchair_Panel_3 s_Hammock_Panel_1 s_Hammock_Panel_2 s_Hammock_Panel_4 s_Armchair_Night_1 s_Armchair_Night_2 s_Armchair_Night_3 s_Stool_Night_1 s_Stool_Night_2 s_Stool_Night_3

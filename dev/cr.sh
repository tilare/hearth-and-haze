# pictures of folded legs: bash cr.sh <seat>
cd "$(dirname "$0")"; for r in Panel Coat Walk Night; do echo "cross61 $r ${1:-HearthCushion}"; done | SHOT=shot61 bash snap.sh 2>&1 | grep -i "error" | sort | uniq -c | head
python sheet36.py a.jpg 4 480 $(for r in Panel Coat Walk Night; do for i in 1 2 3 4; do echo cr_${r}_$i; done; done)

# The whole suite, twelve launches at a time. Every group has its own empty save.
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; P="${W%/dev}"
rm -rf isolated/[a-z]*
# go <script> <group> [save folder]
go(){ mkdir -p isolated/${3:-$2}; APPDATA="$W/isolated/${3:-$2}" timeout 110 "$G" --headless --fixed-fps 60 --quit-after 40000 --path "$P" -s "$W/$1.gd" -- $2 > t_$2.txt 2>&1; }
pool(){ while [ $(jobs -rp | wc -l) -ge 12 ]; do wait -n; done; }
each(){ s=$1; shift; for p in "$@"; do pool; go $s $p & done; }
D="isolated/save/Godot/app_userdata/Hearth & Haze"
{ go test6 save1 save; go test6 save2 save; echo "garbage [[[" > "$D/progress.cfg"; go test6 save3 save; } &
{ go test8 keep1 keep; go test8 keep2 keep; } &
{ go test9 skeep1 skeep; go test9 skeep2 skeep; } &
each test15 figure motion grasp ways reach ring seats ceiling arrival chimneys fireworks curios train slip dome shelf sky swim house smaller closeby ride emotes chronicle chessrules
each test16 clubway clubbar clubseats clubtour clubwalls housewalls clubrooms clubmusic clubreach clubsmall clubsongs blisstrip blissbar clubcrowd clubcircle clubtoys
each test18 oddcap living grove greattree eyes
each test17 openings orrery ropes galaxy isles whale
each test13 setup page keys texts discord anew undo
each test12 rod catches keepsakes globe fill habits mirror reflect arms grips wardrobe jar egg passers mug burn flip style taking weed slim tub around portal fungi chess notes tower niche
each test11 lantern board meteors opening menu venom places wand ward small
each test7 course doses tiny edge orb toad
each test10 hang daylight vale clear porch tea sips bumps brush smoke
each test9 lute stars door phrases
each test8 cat skull raven plant voices
each test6 codex book
each test5 clock weathers glass tap debug
each test3 items unlock dragon
each test2 fire seats records settings
each test walls balcony moves props
wait
for p in oddcap living grove greattree eyes discord anew walls balcony moves props fire seats records settings items unlock dragon clock weathers glass tap debug codex book course doses tiny edge orb toad cat skull raven plant voices keep1 keep2 lute phrases stars door skeep1 skeep2 hang daylight vale clear porch tea sips bumps brush smoke lantern board meteors opening menu venom places wand ward small rod catches keepsakes globe fill habits mirror reflect arms grips wardrobe jar egg passers mug burn flip style taking weed slim tub around portal fungi chess notes tower niche setup page keys texts figure motion ways reach ring seats ceiling arrival chimneys fireworks curios train slip dome shelf sky swim house smaller closeby ride emotes chronicle chessrules grasp clubway clubbar clubseats clubtour clubwalls housewalls clubrooms clubmusic clubreach clubsmall clubsongs blisstrip blissbar clubcrowd clubcircle clubtoys orrery ropes galaxy isles whale; do echo "[$p] pass $(grep -c ^PASS t_$p.txt) $(grep FAILS t_$p.txt)"; grep -E "^FAIL |SCRIPT ERROR|Parse Error|user dir" -A1 t_$p.txt | grep -vE "^PASS|^--" | head -8; done

# saving: three real launches on one save, the last with a damaged file
for p in save1 save2 save3; do echo "[$p] pass $(grep -c ^PASS t_$p.txt) $(grep FAILS t_$p.txt)"; grep -E "^FAIL |SCRIPT ERROR|Parse Error|WARNING: Progress" -A1 t_$p.txt | grep -vE "^PASS|^--" | head -8; done
bash launcher.sh
bash public.sh | grep -v "to download"
node beat75.js
bash pair.sh
(cd .. && python dev/doc.py --check)

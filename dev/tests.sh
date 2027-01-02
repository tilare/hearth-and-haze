# The whole suite, twelve launches at a time. Every group has its own empty save. It runs to its end, then names what failed and exits with 1.
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; . ./judge.sh; P="${W%/dev}"
rm -rf isolated/[a-z]* t_*.txt; bad=()
# go <script> <group> [save folder] [name of the output]
go(){ mkdir -p isolated/${3:-$2}; APPDATA="$W/isolated/${3:-$2}" timeout 110 "$G" --headless --fixed-fps 60 --quit-after 40000 --path "$P" -s "$W/$1.gd" -- $2 > t_${4:-$2}.txt 2>&1; }
pool(){ while [ $(jobs -rp | wc -l) -ge 12 ]; do wait -n; done; }
# Two scripts may have a group of the same name: the second is called after its script too.
each(){ s=$1; shift; for p in "$@"; do n=$p; [[ " ${ran[*]} " = *" $p "* ]] && n=${p}_$s; ran+=($n); pool; go $s $p $n $n & done; }
ran=(keep1 keep2 skeep1 skeep2)
D="isolated/save/Godot/app_userdata/Hearth & Haze"
{ go test6 save1 save; go test6 save2 save; echo "garbage [[[" > "$D/progress.cfg"; go test6 save3 save; } &
{ go test8 keep1 keep; go test8 keep2 keep; } &
{ go test9 skeep1 skeep; go test9 skeep2 skeep; } &
each test15 figure motion grasp ways reach ring seats ceiling arrival chimneys fireworks curios train slip dome shelf sky swim house smaller closeby ride emotes chronicle chessrules
each test16 clubway clubbar clubseats clubtour clubwalls housewalls clubrooms clubmusic clubreach clubsmall clubsongs blisstrip blissbar clubcrowd clubcircle clubtoys
each test18 oddcap living grove greattree eyes walls_hide warmup
each test19 rainbow ice autumn
each test17 openings orrery ropes galaxy isles land range village folk forest moon sun sundays mirrored aurora storm ways whale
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
JUDGE_ALSO="user dir"; judged_all "${ran[@]}"

# saving: three real launches on one save, the last with a damaged file
JUDGE_ALSO="WARNING: Progress"; judged_all save1 save2 save3; JUDGE_ALSO=
# The two launchers mostly wait, so they run side by side. The games in company need the processor for themselves.
bash launcher.sh > t_said_launcher.txt 2>&1 & launcher=$!; bash public.sh > t_said_public.txt 2>&1 & public=$!
wait $launcher || bad+=(launcher); cat t_said_launcher.txt; wait $public || bad+=(public); grep -v "to download" t_said_public.txt; bash pair.sh > t_said_pair.txt 2>&1 || bad+=(pair); cat t_said_pair.txt
node beat75.js > t_beat.txt; b=$?; cat t_beat.txt; [ $b = 0 ] && grep -q "^FAILS 0" t_beat.txt || bad+=(beat)
(cd .. && python dev/doc.py --check) || bad+=(documents)
if [ ${#bad[@]} -gt 0 ]; then echo "THE SUITE FAILED: ${bad[*]}"; exit 1; fi
echo "EVERYTHING PASSED"

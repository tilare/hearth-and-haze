# The standard set of stage 9 views, on sheets a (room), b (light), c (outside)
cd "$(dirname "$0")"; rm -rf isolated/sh*
printf 'walls sunset\ntops\nlight morning+clear day+clear sunset+clear\nlight night+clear day+rain night+rain\nvalley\n' | bash shots.sh | grep -v "resources still\|clear (core\|^--"
python sheet.py a.jpg 3 wall0 wall1 wall2 wall3 wall4 wall5 wall6 wall7 top0 top1 top2 top3
python sheet.py b.jpg 3 $(for q in morning_clear day_clear sunset_clear night_clear day_rain night_rain; do echo l_${q}_n l_${q}_s l_${q}_o; done)
python sheet.py c.jpg 2 v_morning v_day v_sunset v_night

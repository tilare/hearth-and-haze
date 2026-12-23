# starts44.sh [times]: that many starts and quits with DLSS and a film, one after another
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; good=0
for i in $(seq ${1:-20}); do mkdir -p isolated/st44; APPDATA="$W/isolated/st44" timeout 90 "$G" --audio-driver Dummy --path "${W%/dev}" --windowed -s "$W/shot44.gd" -- start44 > st44.txt 2>&1; c=$?; r=$(grep RUN st44.txt); echo "$i exit $c $r"; [ $c = 0 ] && case "$r" in *active*"film true"*) good=$((good+1));; esac; done; echo "GOOD $good"

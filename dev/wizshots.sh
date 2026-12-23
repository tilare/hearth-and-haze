# Pictures of the wizard in the game, about a minute; then python wizsheet.py. Lines for shots.sh may come as arguments.
cd "$(dirname "$0")" || exit 1; rm -rf isolated/sh[0-9]*
if [ $# = 0 ]; then set -- "wiz stand" "wiz item LongPipe" "wiz item Joint" "wiz item Tankard" "wiz item Teacup" "wiz item Lute" "wiz item WateringCan" "wiz item FishingRod" "wiz book" "wiz wand" "wiz seat Armchair" "wiz seat Hammock" "wiz floor" "wiz walk" "wiz trip toad_venom 4" "wiz trip star_tincture 80" "wiz trip moon_caps 60"; fi
printf '%s\n' "$@" | bash shots.sh | grep -v "resources still in use\|resource.cpp"

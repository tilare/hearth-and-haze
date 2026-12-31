# Read by tests.sh, some.sh, pair.sh, launcher.sh and public.sh: judged <name> <output file> [lines] prints one result and fails unless
# it ran to its end ("FAILS 0"), passed at least one check, and met no error in a script. JUDGE_ALSO shows more lines, without failing.
judged(){ local n; n=$(grep -c ^PASS "$2" 2>/dev/null); echo "[$1] pass ${n:-0} $(grep -h ^FAILS "$2" 2>/dev/null || echo 'FAIL did not finish')"
	grep -E "^FAIL |SCRIPT ERROR|Parse Error${JUDGE_ALSO:+|$JUDGE_ALSO}" -A1 "$2" 2>/dev/null | grep -vE "^PASS|^--|^FAILS|${JUDGE_NOT:-^--}" | head -${3:-8}
	[ "${n:-0}" -gt 0 ] && grep -qE "^FAILS 0\s*$" "$2" && ! grep -qE "^FAIL |SCRIPT ERROR|Parse Error" "$2"; }
# judged_all <names>: judges t_<name>.txt of each and adds what failed to the list bad. One look at all files finds those with nothing to
# tell, since starting programs is slow on Windows; every other one, also a missing file, goes through judged.
judged_all(){ local n c p f=(); local -A fine; for p in "$@"; do f+=("t_$p.txt"); done
	while read -r n c; do fine[$n]=$c; done < <(awk -v also="$JUDGE_ALSO" '
		/^PASS/ { pass[FILENAME]++ } /^FAILS/ { ends[FILENAME]++; if ($0 ~ /^FAILS 0[ \t\r]*$/) zero[FILENAME] = 1 }
		/^FAIL |SCRIPT ERROR|Parse Error/ || (also != "" && $0 ~ also) { tell[FILENAME] = 1 }
		END { for (f in pass) if (zero[f] && ends[f] == 1 && !tell[f]) print f, pass[f] }' "${f[@]}" 2>/dev/null)
	for p in "$@"; do if [ -n "${fine[t_$p.txt]}" ]; then echo "[$p] pass ${fine[t_$p.txt]} FAILS 0"; else judged $p t_$p.txt || bad+=($p); fi; done; }

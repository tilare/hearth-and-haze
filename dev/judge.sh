# Read by tests.sh, some.sh, pair.sh, launcher.sh and public.sh: judged <name> <output file> [lines] prints one result and fails unless
# it ran to its end ("FAILS 0"), passed at least one check, and met no error in a script. JUDGE_ALSO shows more lines, without failing.
judged(){ local n; n=$(grep -c ^PASS "$2" 2>/dev/null); echo "[$1] pass ${n:-0} $(grep -h ^FAILS "$2" 2>/dev/null || echo 'FAIL did not finish')"
	grep -E "^FAIL |SCRIPT ERROR|Parse Error${JUDGE_ALSO:+|$JUDGE_ALSO}" -A1 "$2" 2>/dev/null | grep -vE "^PASS|^--|^FAILS|${JUDGE_NOT:-^--}" | head -${3:-8}
	[ "${n:-0}" -gt 0 ] && grep -qE "^FAILS 0\s*$" "$2" && ! grep -qE "^FAIL |SCRIPT ERROR|Parse Error" "$2"; }

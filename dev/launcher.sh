# launcher.sh: tests of the launcher against small throwaway repositories in isolated/launcher. Silent, no internet.
cd "$(dirname "$0")" || exit 1; W=$(pwd -W); . ./where.sh; O=t_launcher.txt
rm -rf isolated/launcher; mkdir -p isolated/launcher/save; cd isolated/launcher || exit 1
export GIT_CONFIG_GLOBAL="$W/isolated/launcher/gitconfig" GIT_CONFIG_NOSYSTEM=1
git config --global user.name Tester; git config --global user.email tester@example.invalid; git config --global init.defaultBranch main; git config --global protocol.file.allow always
git config --global filter.lfs.clean "git-lfs clean -- %f"; git config --global filter.lfs.smudge "git-lfs smudge -- %f"; git config --global filter.lfs.process "git-lfs filter-process"; git config --global filter.lfs.required true
say(){ git add -A; git commit -q -m "$1"; }
{
git init -q --bare hub.git; git clone -q hub.git work; cd work
mkdir launcher props; printf '*.res filter=lfs diff=lfs merge=lfs -text\n' > .gitattributes; printf '.godot/\n' > .gitignore
echo one > notes.txt; echo a > "props/two words.txt"; echo l > launcher/launcher.gd; head -c 3000 /dev/urandom > props/cat.res; say 'The first version'; git push -q origin main
cd ..; for n in current behind collide apart ahead split branch several self fails refused; do git clone -q hub.git "$n & co"; done
cd work
echo two > notes.txt; head -c 900000 /dev/urandom > props/cat.res; say $'A softer cat\n\n- The cat is softer.\n- It purrs, and goes on\n  purring for longer.\n\nCo-Authored-By: Somebody <s@example.invalid>'
echo x > props/tool.txt; say $'Tools moved\n\n- Nothing to see [b]here[/b].\n\nKind: technical'
git push -q origin main
cd ..; echo mine > "collide & co/notes.txt"; echo mine > "apart & co/props/two words.txt"; echo new > "apart & co/own.txt"
for n in ahead split; do cd "$n & co"; echo o > own.txt; say 'My own change'; cd ..; done
(cd "ahead & co"; git pull -q --rebase); (cd "branch & co"; git switch -q -c idea)
(cd "current & co"; git pull -q)
} > setup.txt 2>&1
cd "$W"; APPDATA="$W/isolated/launcher/save" timeout 110 "$G" --headless --audio-driver Dummy --path "${W%/dev}/launcher" -s "$W/launcher41.gd" -- "$W/isolated/launcher" > $O 2>&1
echo "[launcher] pass $(grep -c ^PASS $O) $(grep FAILS $O)"; grep -E "^FAIL |SCRIPT ERROR|Parse Error" -A1 $O | grep -vE "^PASS|^--" | head -12
grep -q "FAILS 0" $O

# installer.sh <folder with the launcher> <version> <out folder>: makes Hearth-and-Haze-Setup.exe with Inno Setup, a portable copy of which lies in
# "../Hearth & Haze Builds/parts/inno" (from github.com/jrsoftware/issrc, run with /PORTABLE=1). Called by makerelease.sh.
mkdir -p "$3"; APP=$(cygpath -aw "$1"); OUT=$(cygpath -aw "$3"); cd "$(dirname "$0")" || exit 1; HERE=$(cd .. && pwd); I="${INNO:-$HERE/../Hearth & Haze Builds/parts/inno}/ISCC.exe"; w(){ cygpath -w "$(cd "$1" && pwd)"; }
[ -f "$I" ] || { echo "Inno Setup is missing, see the top of installer.sh"; exit 1; }
A=isolated/installer_art; rm -rf $A; mkdir -p $A; python installer/art.py $A || exit 1
MSYS2_ARG_CONV_EXCL='*' "$I" /Q "/DVersion=$2" "/DApp=$APP" "/DOut=$OUT" "/DArt=$(w $A)" "$(w installer)\\setup.iss" || exit 1
rm -rf $A; ls -la "$OUT\\Hearth-and-Haze-Setup.exe" | awk '{printf "installer %.1f MB\n", $5/1e6}'

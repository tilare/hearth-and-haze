# Opens the launcher (launcher/). Started by Play.bat, which stays the thing to double-click.
# Play.bat -Simple does without the launcher: it updates, imports and starts the game by itself. That is the
# way out if a broken launcher was ever shared. -Editor opens the Godot editor that way, -NoStart only updates.
# It never overwrites or removes anybody's work: Git only moves forward, or not at all.
param([switch]$Simple, [switch]$Editor, [switch]$NoStart)
$ErrorActionPreference = 'Continue'
$env:GIT_MERGE_AUTOEDIT = 'no'
$root = Split-Path $PSScriptRoot -Parent
Set-Location -LiteralPath $root

function Say([string]$text, [string]$color = 'Gray') { Write-Host $text -ForegroundColor $color }

function Find-Godot {
	$file = Join-Path $PSScriptRoot 'local.sh'
	if (Test-Path -LiteralPath $file) {
		$match = Select-String -LiteralPath $file -Pattern '^\s*GODOT="?([^"]+)"?' | Select-Object -First 1
		if ($match) {
			$path = $match.Matches[0].Groups[1].Value.Trim()
			if (Test-Path -LiteralPath $path) { return $path }
		}
	}
	$own = Join-Path $root 'tools/godot/Godot_v4.8-stable_win64_console.exe'
	if (Test-Path -LiteralPath $own) { return $own }
	$usual = 'F:/Godot/Godot_v4.8-stable_win64_console.exe'
	if (Test-Path -LiteralPath $usual) { return $usual }
	Say 'Please choose Godot_v4.8-stable_win64_console.exe (asked only once).' 'Yellow'
	Add-Type -AssemblyName System.Windows.Forms
	$dialog = New-Object System.Windows.Forms.OpenFileDialog
	$dialog.Title = 'Where is Godot 4.8? Choose the file ending in _console.exe'
	$dialog.Filter = 'Godot|Godot*.exe'
	if ($dialog.ShowDialog() -ne 'OK') { return $null }
	$path = $dialog.FileName.Replace('\', '/')
	$line = "GODOT=`"$path`"`n"
	[IO.File]::AppendAllText($file, $line, (New-Object System.Text.UTF8Encoding $false))
	return $path
}

function Update-Game {
	if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
		Say 'Git is not installed, so there is no update. Starting what is here.' 'Yellow'; return
	}
	$branch = (git rev-parse --abbrev-ref HEAD 2>$null)
	if ($branch -ne 'main') {
		Say "You are on the branch '$branch', so nothing is updated." 'Yellow'; return
	}
	Say 'Looking for a newer version...'
	git lfs install --local 2>&1 | Out-Null
	# GitHub refuses larger uploads that are sent in pieces
	git config --local http.postBuffer 157286400
	git fetch --quiet origin main 2>&1 | Out-Null
	if ($LASTEXITCODE -ne 0) {
		Say 'GitHub cannot be reached. Starting the version that is here.' 'Yellow'; return
	}
	$behind = [int](git rev-list --count HEAD..origin/main)
	$ahead = [int](git rev-list --count origin/main..HEAD)
	if ($ahead -gt 0) { Say "$ahead commit(s) of yours are not on GitHub yet." 'Yellow' }
	if ($behind -eq 0) { Say 'This is the latest version.' 'Green'; return }
	if ($ahead -gt 0) {
		Say 'GitHub has newer work too, and the two must be joined first (git pull --rebase). Starting the version that is here.' 'Yellow'; return
	}
	Say "$behind new change(s):" 'Green'
	git --no-pager log --format='  %an: %s' HEAD..origin/main
	git merge --ff-only --quiet origin/main 2>&1 | Out-Null
	if ($LASTEXITCODE -ne 0) {
		Say 'Not updated: files you changed and have not committed are also changed in the new version.' 'Yellow'
		Say 'Your work is untouched. Commit it, then start this again. Starting the version that is here.' 'Yellow'; return
	}
	Say 'Updated.' 'Green'
}

# A downloaded release brings its own Git. One that is installed goes first.
$git = Join-Path $root 'tools/git/cmd'
if (-not (Get-Command git -ErrorAction SilentlyContinue) -and (Test-Path -LiteralPath $git)) { $env:PATH = "$git;$env:PATH" }
# It leaves out Git's second copy of every large file. Looking at the files once makes it again, so that
# an update does not download everything anew.
if ((Get-Command git -ErrorAction SilentlyContinue) -and (Test-Path -LiteralPath "$root/.git") -and -not (Test-Path -LiteralPath "$root/.git/lfs/objects")) {
	Say 'Unpacking for the first time. This takes a minute...'
	git lfs install --local 2>&1 | Out-Null
	git status --short 2>&1 | Out-Null
}

$simple = $Simple -or $Editor -or $NoStart
if ($simple) { Update-Game }
$godot = Find-Godot
if (-not $godot) { Say 'Without Godot 4.8 the game cannot start.' 'Red'; exit 1 }
$window = $godot -replace '_console\.exe$', '.exe'
if (-not (Test-Path -LiteralPath $window)) { $window = $godot }

if (-not $simple) {
	Start-Process -FilePath $window -ArgumentList @('--path', "`"$root\launcher`"")
	exit 0
}

# Import only when the version differs from the one imported last.
$stamp = Join-Path $root '.godot/imported_version'
$now = (git rev-parse HEAD 2>$null)
$last = if (Test-Path -LiteralPath $stamp) { (Get-Content -LiteralPath $stamp -Raw).Trim() } else { '' }
if ($now -ne $last) {
	Say 'Preparing the new files. The first time takes a few minutes...'
	& $godot --headless --path $root --import 2>&1 | Out-Null
	if ($LASTEXITCODE -ne 0) { Say 'Godot could not prepare the files.' 'Red'; exit 1 }
	Set-Content -LiteralPath $stamp -Value $now
}
if ($NoStart) { exit 0 }

$list = @('--path', "`"$root`"")
if ($Editor) { $list += '--editor' }
Start-Process -FilePath $window -ArgumentList $list
exit 0

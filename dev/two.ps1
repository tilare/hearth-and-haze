# Started by two.bat. The first window begins with a copy of the real save, the second with an empty one.
$root = Split-Path $PSScriptRoot -Parent
$godot = $null
$file = Join-Path $PSScriptRoot 'local.sh'
if (Test-Path -LiteralPath $file) {
	$match = Select-String -LiteralPath $file -Pattern '^\s*GODOT="?([^"]+)"?' | Select-Object -First 1
	if ($match) { $godot = $match.Matches[0].Groups[1].Value.Trim() }
}
foreach ($place in @((Join-Path $root 'tools/godot/Godot_v4.8-stable_win64_console.exe'), 'F:/Godot/Godot_v4.8-stable_win64_console.exe')) {
	if (-not ($godot -and (Test-Path -LiteralPath $godot))) { $godot = $place }
}
if (-not (Test-Path -LiteralPath $godot)) { Write-Host 'Godot was not found. Start Play.bat once, it asks where it is.'; exit 1 }
$real = Join-Path $env:APPDATA 'Godot/app_userdata/Hearth & Haze'
foreach ($number in 1, 2) {
	$data = Join-Path $PSScriptRoot "isolated/two_$number"
	$save = Join-Path $data 'Godot/app_userdata/Hearth & Haze'
	if (Test-Path -LiteralPath $data) { Remove-Item -LiteralPath $data -Recurse -Force }
	New-Item -ItemType Directory -Force $save | Out-Null
	if ($number -eq 1 -and (Test-Path -LiteralPath "$real/progress.cfg")) { Copy-Item -LiteralPath "$real/progress.cfg" $save }
	# In a window, so that both fit on the screen, and quiet, since there are two of them.
	[IO.File]::WriteAllText("$save/settings.cfg", "[video]`nwindow_mode=2`nfps_limit=60`n[audio]`nMaster=0.2`n")
	$start = New-Object System.Diagnostics.ProcessStartInfo $godot
	$start.Arguments = "--path `"$root`" --windowed --resolution 1200x675 --position $(if ($number -eq 1) { '40,60' } else { '1280,60' }) -- two-windows"
	$start.UseShellExecute = $false
	$start.EnvironmentVariables['APPDATA'] = $data
	[System.Diagnostics.Process]::Start($start) | Out-Null
}

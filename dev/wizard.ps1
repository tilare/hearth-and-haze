# Started by wizard.bat: the slim wizard in the room, to walk around with the mouse. Its save is a temporary one.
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
$data = Join-Path $PSScriptRoot 'isolated/wizard'
New-Item -ItemType Directory -Force $data | Out-Null
$start = New-Object System.Diagnostics.ProcessStartInfo $godot
$start.Arguments = "--path `"$root`" --audio-driver Dummy --windowed --resolution 1600x900 -s `"$PSScriptRoot/viewer56.gd`" -- viewer"
$start.UseShellExecute = $false
$start.EnvironmentVariables['APPDATA'] = $data
[System.Diagnostics.Process]::Start($start).WaitForExit()

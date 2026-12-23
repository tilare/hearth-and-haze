# What Windows really shows of a window, generated frames included: grab46.ps1 <window handle> <path without ending> <how many>
param([long]$Handle, [string]$Out, [int]$Count = 3)
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices;
public class Grab { [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr w, IntPtr dc, uint flags);
[DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr w, out RECT r); [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
public struct RECT { public int L, T, R, B; } }
"@
[void][Grab]::SetProcessDPIAware(); $r = New-Object Grab+RECT; [void][Grab]::GetClientRect([IntPtr]$Handle, [ref]$r)
for ($i = 0; $i -lt $Count; $i++) {
	$b = New-Object System.Drawing.Bitmap $r.R, $r.B; $g = [System.Drawing.Graphics]::FromImage($b); $dc = $g.GetHdc()
	[void][Grab]::PrintWindow([IntPtr]$Handle, $dc, 3); $g.ReleaseHdc($dc); $b.Save("$Out$i.png"); $g.Dispose(); $b.Dispose(); Start-Sleep -Milliseconds 137
}

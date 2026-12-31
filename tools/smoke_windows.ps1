<#
.SYNOPSIS
  Builds the Windows release app, starts it, checks that it stays alive and
  is responding, then closes it. Used as a launch smoke test, not as a UI test.
#>
param([int]$Seconds = 12, [switch]$SkipBuild)
$ErrorActionPreference = 'Stop'
Set-Location (Split-Path $PSScriptRoot -Parent)
if (-not $SkipBuild) { flutter build windows --release; if ($LASTEXITCODE -ne 0) { throw 'build failed' } }
$exe = Get-ChildItem build\windows -Recurse -Filter 'vietnamese_learning.exe' | Where-Object { $_.FullName -match 'Release' } | Select-Object -First 1
if (-not $exe) { throw 'vietnamese_learning.exe not found' }
$p = Start-Process -FilePath $exe.FullName -PassThru
try {
  Start-Sleep -Seconds $Seconds
  $p.Refresh()
  if ($p.HasExited) { throw "app exited early with code $($p.ExitCode)" }
  if (-not $p.Responding) { throw 'process is not responding' }
  # A Flutter window stays hidden until the first frame is drawn. On a locked or
  # headless desktop that never happens, so a missing window is reported, not failed.
  if ($p.MainWindowHandle -eq 0) { Write-Warning 'no visible main window (locked or headless session?)' }
  "OK: running after $Seconds s, window title '$($p.MainWindowTitle)', working set $([int]($p.WorkingSet64/1MB)) MB"
} finally {
  if (-not $p.HasExited) { $null = $p.CloseMainWindow(); Start-Sleep 2; if (-not $p.HasExited) { $p.Kill() } }
}
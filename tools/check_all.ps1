# Runs the same checks as CI. Usage: powershell -File tools/check_all.ps1 [-SkipApp]
param([switch]$SkipApp)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
function Step($name, [scriptblock]$body) {
  Write-Host "`n== $name" -ForegroundColor Cyan
  & $body
  if ($LASTEXITCODE -ne 0) { throw "FAILED: $name" }
}
foreach ($p in 'phonics_engine', 'learning_core') {
  Push-Location "$root/packages/$p"
  Step "$p pub get" { dart pub get }
  Step "$p format" { dart format --output=none --set-exit-if-changed . }
  Step "$p analyze" { dart analyze --fatal-infos }
  Step "$p test" { dart test }
  Pop-Location
}
Push-Location "$root/packages/learning_core"
Step 'content validation' { dart run learning_core:validate_content ../../content/packs/demo_original }
Pop-Location
if (-not $SkipApp) {
  Push-Location $root
  Step 'app pub get' { flutter pub get }
  Step 'app format' { dart format --output=none --set-exit-if-changed lib test integration_test }
  Step 'app analyze' { flutter analyze --fatal-infos }
  Step 'app test' { flutter test }
  Pop-Location
}
Write-Host "`nAll checks passed." -ForegroundColor Green
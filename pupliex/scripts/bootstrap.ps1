param([Parameter(Mandatory=$true)][string]$ResourceZip)
$ErrorActionPreference = "Stop"
$Pack = (Resolve-Path -LiteralPath $ResourceZip).Path
$Root = Split-Path -Parent $PSScriptRoot
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) { throw "Flutter SDK is required." }
function Invoke-Checked {
    param([string]$Command, [string[]]$Arguments)
    & $Command @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Command exited with code $LASTEXITCODE" }
}
Push-Location $Root
try {
    if (-not (Test-Path "android/app/build.gradle.kts") -or -not (Test-Path "lib/main.dart")) { throw "Existing Pupilex scaffold required." }
    if (Get-Command py -ErrorAction SilentlyContinue) {
        Invoke-Checked -Command "py" -Arguments @("-3","scripts/install_resources.py",$Pack)
    } elseif (Get-Command python -ErrorAction SilentlyContinue) {
        Invoke-Checked -Command "python" -Arguments @("scripts/install_resources.py",$Pack)
    } else { throw "Python 3 is required." }
    Invoke-Checked -Command "flutter" -Arguments @("pub","get")
    Invoke-Checked -Command "flutter" -Arguments @("analyze","--no-fatal-infos")
    Invoke-Checked -Command "flutter" -Arguments @("test")
    Write-Host "Setup complete. Run flutter run or follow PHASE8_ANDROID.md for signed builds."
} finally { Pop-Location }

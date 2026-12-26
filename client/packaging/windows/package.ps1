param([string]$Version, [string]$OutputDirectory, [switch]$Test)
$ErrorActionPreference = 'Stop'
if ($Test) {
    Invoke-RewireCargo @('test','--release','--locked','-p','rewire-agent','-p','rewire-core','--','--test-threads=1')
}
Invoke-RewireCargo @('build','--profile','dist','--locked','-p','rewire-agent')
$file = Get-Item -LiteralPath "$env:CARGO_TARGET_DIR\dist\rewire-agent.exe"
if ($file.VersionInfo.ProductVersion -ne $Version -or $file.VersionInfo.FileVersion -ne $Version) {
    throw 'Incorrect EXE version'
}
$exe = Join-Path $OutputDirectory "Rewire-Agent-v$Version-Windows-x64.exe"
[System.IO.File]::Copy($file.FullName,$exe,$false)
if ((Get-FileHash -LiteralPath $exe).Hash -ne (Get-FileHash -LiteralPath $file.FullName).Hash) {
    throw 'Output hash mismatch'
}
$exe

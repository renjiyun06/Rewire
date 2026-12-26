param([string]$Version, [string]$OutputDirectory, [switch]$Test)
$ErrorActionPreference = 'Stop'
$target = 'x86_64-unknown-linux-musl'
$sysroot = (rustc.exe --print sysroot).Trim()
if ($LASTEXITCODE) { throw 'rustc --print sysroot failed' }
if (!(Test-Path -LiteralPath "$sysroot\lib\rustlib\$target\lib")) {
    throw "Missing the Rust standard library for $target. Run rustup target add $target with the project toolchain."
}
$env:CARGO_TARGET_X86_64_UNKNOWN_LINUX_MUSL_LINKER = 'rust-lld'
$env:Path = "$sysroot\lib\rustlib\x86_64-pc-windows-msvc\bin;$env:Path"
if ($Test) {
    # Windows can link Linux test executables but cannot run them natively.
    Invoke-RewireCargo @('test','--no-run','--release','--locked','--target',$target,'-p','rewire-agent-linux','-p','rewire-core')
}
Invoke-RewireCargo @('build','--profile','dist','--locked','--target',$target,'-p','rewire-agent-linux')
$binary = "$env:CARGO_TARGET_DIR\$target\dist\rewire-agent-linux"
$deb = Join-Path $OutputDirectory "rewire-agent_$($Version)_amd64.deb"
& python.exe -X utf8 -B (Join-Path $PSScriptRoot 'package.py') $binary $Version $deb
if ($LASTEXITCODE -or !(Test-Path -LiteralPath $deb -PathType Leaf)) { throw 'Building the Ubuntu package failed' }
$deb

[CmdletBinding()]
param(
    [switch]$Test,
    [ValidateSet('All','Windows','Ubuntu')][string]$Platform = 'All'
)
$ErrorActionPreference = 'Stop'
$version = (Get-Content -LiteralPath (Join-Path $PSScriptRoot 'VERSION') -Encoding UTF8 -Raw).Trim()
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid VERSION' }
$revision = '6df64091da05baec40e37acff4fcc251d8a0d827'
$digest = '9CD4693DCDCCB1897EF593E089B26C9C274F8DD744D6CD70E5116A256A852589'
$cache = Join-Path $PSScriptRoot 'out\build-rust'
$work = [System.Diagnostics.Process]::GetCurrentProcess()
$originalMask = $work.ProcessorAffinity
$previous = @{}
foreach ($name in @('Path','CARGO_HOME','RUSTUP_HOME','CARGO_TARGET_DIR','CARGO_BUILD_JOBS','CARGO_TARGET_X86_64_UNKNOWN_LINUX_MUSL_LINKER')) {
    $previous[$name] = [Environment]::GetEnvironmentVariable($name,'Process')
}
# Windows PowerShell treats redirected native stderr as ErrorRecords.
# Preserve Cargo diagnostics and check its exit status explicitly.
function Invoke-RewireCargo([string[]]$Options) {
    $ErrorActionPreference = 'Continue'
    & cargo.exe @Options 2>&1 | ForEach-Object { Write-Host "$_" }
    if ($LASTEXITCODE) { throw "Cargo exited with $LASTEXITCODE" }
}
Push-Location -LiteralPath $PSScriptRoot
try {
    $mask = $originalMask.ToInt64() -band (-bnot 0xF0)
    if ($mask) { $work.ProcessorAffinity = [IntPtr]$mask }
    [System.IO.Directory]::CreateDirectory($cache) | Out-Null
    if (Test-Path -LiteralPath "$cache\cargo\bin\cargo.exe") {
        $env:CARGO_HOME = "$cache\cargo"
        $env:RUSTUP_HOME = "$cache\rustup"
        $env:Path = "$env:CARGO_HOME\bin;$env:Path"
    }
    $env:CARGO_TARGET_DIR = "$cache\target"
    $env:CARGO_BUILD_JOBS = '6'
    if (!(Get-Command cargo.exe -ErrorAction SilentlyContinue)) { throw 'Install Rust for x86_64-pc-windows-msvc.' }
    if (!(Test-Path -LiteralPath "$cache\rune-$revision\crates\rune\Cargo.toml")) {
        $archive = "$cache\rune.tar.gz"
        if (!(Test-Path -LiteralPath $archive)) {
            curl.exe --fail --location --retry 3 --output $archive "https://codeload.github.com/anomalyco/rune/tar.gz/$revision"
            if ($LASTEXITCODE) { throw 'Cannot download Rune' }
        }
        if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $digest) { throw 'Rune archive digest mismatch' }
        tar.exe -xzf $archive -C $cache
        if ($LASTEXITCODE) { throw 'Cannot extract Rune' }
    }
    if ($Platform -ne 'Ubuntu') { & (Join-Path $PSScriptRoot 'prepare-caption.ps1') }
    $manifest = cargo.exe metadata --locked --no-deps --format-version 1 | ConvertFrom-Json
    if ($LASTEXITCODE -or !$manifest.packages) { throw 'Missing Cargo workspace metadata' }
    foreach ($component in @('rewire-core','rewire-agent','rewire-agent-linux')) {
        $package = $manifest.packages | Where-Object { $_.name -eq $component }
        if ($package.version -ne $version) { throw "Version mismatch for $component" }
    }
    $dir = Join-Path $PSScriptRoot ('out\' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
    $null = New-Item -Path $dir -ItemType Directory
    $files = @(
        foreach ($system in @('windows','ubuntu')) {
            if ($Platform -eq 'All' -or $Platform -eq $system) {
                & (Join-Path $PSScriptRoot "packaging\$system\package.ps1") -Version $version -OutputDirectory $dir -Test:$Test
            }
        }
    )
    $results = foreach ($path in $files) {
        $file = Get-Item -LiteralPath $path
        $hash = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
        [PSCustomObject]@{File=$file.FullName; Length=$file.Length; SHA256=$hash}
    }
    $checksums = @($results | ForEach-Object { $_.SHA256 + '  ' + [IO.Path]::GetFileName($_.File) })
    [IO.File]::WriteAllText((Join-Path $dir 'SHA256SUMS'),($checksums -join "`n") + "`n",[Text.Encoding]::ASCII)
    $results
} finally {
    Pop-Location
    foreach ($name in $previous.Keys) { [Environment]::SetEnvironmentVariable($name,$previous[$name],'Process') }
    $work.ProcessorAffinity = $originalMask
}

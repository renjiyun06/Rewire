# Use Rune's original Windows caption colors. Restore the single file patched
# by older Rewire builds, leaving other local changes untouched.
$ErrorActionPreference = 'Stop'
$cache = Join-Path $PSScriptRoot 'out\build-rust'
$entry = 'rune-6df64091da05baec40e37acff4fcc251d8a0d827/crates/rune-el/src/runtime_pods/titlebar/caption/buttons.rs'
$src = Join-Path $cache $entry
$original = '44a8041d4d22d601b59a6998c28325bae6e053041bb9e5986d9ceff855bef94f'
$legacy = '317912b2db6658c6fca82556d43e85ddaa42745bb097100696f39b6bfae12dbc'
$hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $src).Hash
if ($hash -eq $original) { return }
if ($hash -ne $legacy) { throw 'Unexpected Rune caption source. Check the pinned revision.' }

$archive = Join-Path $cache 'rune.tar.gz'
if ((Get-FileHash -Algorithm SHA256 -LiteralPath $archive).Hash -ne '9CD4693DCDCCB1897EF593E089B26C9C274F8DD744D6CD70E5116A256A852589') {
    throw 'Rune archive digest mismatch'
}
# Do not preserve the old archive timestamp. Cargo must rebuild the cached crate.
tar.exe -xmzf $archive -C $cache $entry
if ($LASTEXITCODE -or (Get-FileHash -Algorithm SHA256 -LiteralPath $src).Hash -ne $original) {
    throw 'Could not restore original Rune caption colors'
}

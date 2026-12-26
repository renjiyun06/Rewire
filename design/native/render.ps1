$ErrorActionPreference='Stop'
$here = (Get-Item -LiteralPath "$PSScriptRoot\..").FullName
$client = (Get-Item -LiteralPath "$here\..\client").FullName
# Render the production view with test data and no registration or network.
& (Join-Path $client 'prepare-caption.ps1')
$stage = Join-Path $client 'out\design-proof'
[IO.Directory]::CreateDirectory($stage) | Out-Null
$env:CARGO_HOME="$client\out\build-rust\cargo"
$env:RUSTUP_HOME="$client\out\build-rust\rustup"
$env:Path="$env:CARGO_HOME\bin;$env:Path"
$env:CARGO_TARGET_DIR="$client\out\build-rust\target"
$env:CARGO_BUILD_JOBS='6'
$proc=[Diagnostics.Process]::GetCurrentProcess()
$mask=$proc.ProcessorAffinity.ToInt64() -band (-bnot 0xf0)
if($mask){$proc.ProcessorAffinity=[IntPtr]$mask}
Push-Location -LiteralPath $client
try {
    cargo.exe test --locked --offline --release --features ui-preview --bin rewire-agent desktop::tests::compact_reference -- --ignored --exact --test-threads=1
    if ($LASTEXITCODE) {throw 'Could not render the Windows client'}
    $tree=Get-Content -LiteralPath "$stage\proof.json" -Raw -Encoding utf8 | ConvertFrom-Json
    if ($tree.warnings.Count -or $tree.viewport[0] -ne 940 -or $tree.viewport[1] -ne 680) {throw 'Check Rune layout'}
    $boxes=@{}
    foreach ($element in $tree.elements) {if ($element.key) {$boxes[$element.key]=$element.rect}}
    $visible=0
    $region=$boxes['turns-b']
    foreach ($i in 0..7) {
        $reply=$boxes["reply-$i"]
        if ($boxes["ask-$i"][1] -ge $region[1] -and ($reply[1]+$reply[3]) -le ($region[1]+$region[3])) {$visible++}
    }
    if ($visible -lt 5 -or $boxes['editor'][3] -ne 84) {throw 'Unexpected desktop density'}
    $refs = @('tip-new','tip-settings','tip-menu-session','options-hover-fast','options-hover-save','options-hover-cancel','draft-select','activity-bar','activity-open','activity-group','activity-done','activity-remote','activity-failed','proof', 'context-confirm', 'context-start', 'menu-session','menu-view-collapsed','menu-help','brand-175','brand-200','collapsed', 'settings', 'narrow', 'narrow-collapsed', 'options', 'options-narrow', 'options-long', 'fast', 'empty', 'tip-voice', 'tip-attach', 'tip-context', 'tip-caption', 'tip-model', 'tip-send','options-models','options-efforts','leave','restore','settings-narrow')
    foreach ($ref in $refs) {
        $shot = Get-Content -LiteralPath "$stage\$ref.json" -Raw -Encoding UTF8 | ConvertFrom-Json
        $toggle = @($shot.elements | Where-Object { $_.key -eq 'toggle-sidebar' })
        $sidebar = @($shot.elements | Where-Object { $_.key -eq 'sidebar' })
        $panel = $shot.elements | Where-Object { $_.key -eq 'main-panel' }
        $hidden = $ref.EndsWith('collapsed')
        $popup = $ref.StartsWith("options")
        $byKey = @{}
        foreach ($item in $shot.elements) {if ($item.key) {$byKey[$item.key]=$item}}
        $end=$toggle[0].rect[0]+$toggle[0].rect[2]
        foreach ($tag in @('menu-session','menu-view','menu-help')) {
            $entry = $byKey[$tag]
            if (!$entry -or $entry.rect[0] -lt $end -or $entry.rect[3] -lt 28 -or $entry.rect[1]+$entry.rect[3] -gt 36) {throw "Menu hit area $tag in $ref"}
            $end=$entry.rect[0]+$entry.rect[2]
        }
        if ($end -gt 200) {throw "Caption drag space in $ref"}
        if ($ref.StartsWith('menu-')) {
            $key=$ref.Replace('-collapsed','')
            $open=$byKey["$key-panel"].rect
            if (!$open -or $open[0] -ne $byKey[$key].rect[0] -or $open[1] -lt 35 -or $open[2] -gt 213 -or !$byKey['menu-session'].focusable) {throw "Menu anchor $ref"}
        }
        if (!$hidden) {
            $word=$byKey['brand-wordmark'].rect
            if (!$word -or $word[2] -ne 61 -or $word[3] -ne 18 -or $word[0] -lt $byKey['brand-mark'].rect[0]+24) {throw "Wordmark in $ref"}
            $mark=$byKey['brand-mark'].rect
            $hit=$toggle[0].rect
            if (!$mark -or [math]::Abs($hit[0]+$hit[2]/2-$mark[0]-$mark[2]/2) -gt 0.51) {throw "Brand alignment in $ref"}
        }
        if ($ref.StartsWith('settings')) {
            if (!$byKey['settings-footer'] -or !$byKey['save'] -or $byKey['save'].rect[1] -lt $shot.viewport[1]-56 -or $byKey['save'].focusable -ne ($ref -eq 'settings-narrow')) {throw "Settings footer $ref"}
        } elseif ($ref -eq 'leave') {
            if (!$byKey['discard'].focusable -or !$byKey['stay'].focusable -or !$byKey['save-leave'].focusable) {throw "Leave guard $ref"}
        } elseif ($ref -eq 'restore') {
            if (!$byKey['guide-stage'].focusable -or $byKey['guide-confirm']) {throw "Preview stage $ref"}
        } else {
            $editor = $byKey['editor'].rect
            $chip = $byKey['session-options']
            if ($chip.path -notlike '*/editor/composer-tools/session-options' -or
                $chip.rect[1] -lt $editor[1] -or $chip.rect[1]+$chip.rect[3] -gt $editor[1]+$editor[3] -or
                $editor[3] -gt 150 -or !($byKey['draft-b'] -or $byKey['draft-a'])) { throw "Check the composer in $ref" }
            $context = $byKey['composer-context']
            $attach = $byKey['attach'].rect
            if (!$context -or $context.rect[0] -lt $attach[0]+$attach[2] -or
                $context.rect[0]+$context.rect[2] -gt $chip.rect[0] -or
                $context.rect[1] -ne $attach[1] -or $context.rect[2] -lt 95 -or
                ($ref -in @('empty','context-start') -and !$context.disabled) -or
                ($ref -eq 'tip-context' -and (!$context.focusable -or $context.disabled))) {throw "Check context control in $ref"}
            foreach ($reserved in @('attach','voice')) {
                $tool = $byKey[$reserved]
                if (!$tool.disabled -or $tool.focusable -or $tool.help -notlike '*暂未开放*' -or
                    $byKey["tip-$reserved"]) { throw "Check $reserved in $ref" }
            }
            if ($popup) {
                $box = $byKey['execution-settings'].rect
                if (!$box -or $box[1] -lt $byKey['messages'].rect[1] -or $box[1]+$box[3] -gt $editor[1] -or
                    $box[2] -gt 252 -or $box[3] -gt 224 -or !$byKey['turns-b'] -or
                    ($ref -in @('options-models','options-efforts') -and !$byKey['picker-back'].focusable) -or
                    ($ref -notin @('options-models','options-efforts') -and (!$byKey['save-options'].focusable -or $box[3] -gt 156))) { throw "Check the picker in $ref" }
            }
        }
        if ($ref -eq 'context-confirm' -and (!$byKey['context-confirm'].focusable -or !$byKey['context-cancel'].focusable)) { throw 'Missing context dialog' }
        if ($ref -eq 'context-start' -and !$byKey['context-after-2']) { throw 'Missing context divider' }
        if ($ref.StartsWith('activity-')) {
            if ($ref -eq 'activity-remote') {
                if ($byKey['activity-live'] -or !$byKey['reply-1'] -or $byKey['activity-history-sample']) {throw 'Remote activity leak'}
            } elseif ($ref -eq 'activity-done') {
                if ($byKey['activity-live'] -or !$byKey['activity-replay-sample'] -or !$byKey['reply-1']) {throw 'Missing replay'}
            } else {
                if (!$byKey['activity-live'] -or $byKey['reply-1'] -or $byKey['activity-toggle'].rect[3] -ne 28) {throw "Activity strip in $ref"}
                if ($ref -ne 'activity-bar' -and $byKey['activity-list-sample'].rect[3] -ne 140) {throw "Activity height in $ref"}
            }
        }
        if ($shot.warnings.Count -or $toggle.Count -ne 1 -or $toggle[0].focusable -eq ($popup -or $ref -in @('leave','context-confirm')) -or
            $toggle[0].help -ne $toggle[0].label -or ($sidebar.Count -eq 0) -ne $hidden -or
            ($toggle[0].rect -join ',') -ne ($boxes['toggle-sidebar'] -join ',') -or
            ($hidden -and ($panel.rect[0] -ne 0 -or $panel.rect[2] -ne $shot.viewport[0]))) {
            throw "Check the desktop sidebar in $ref"
        }
    }
    $png=@($refs | ForEach-Object {
        if ($_ -eq 'proof') {Join-Path $stage 'proposed.png'} else {Join-Path $stage "$_.png"}
    })
    & (Join-Path $PSScriptRoot 'check-gray.ps1') -Files $png
    Copy-Item -LiteralPath "$stage\proposed.png" -Destination "$here\preview\proposed.png"
    Write-Output "$visible full turns on screen, editor $($boxes['editor'][3]) px"
} finally {
    Pop-Location
}

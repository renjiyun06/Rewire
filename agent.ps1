[CmdletBinding()]
param([ValidateSet('start','stop','status','eval')][string]$Action = 'status', [string]$Code)
$ErrorActionPreference = 'Stop'
$version = (Get-Content -LiteralPath (Join-Path $PSScriptRoot 'client\VERSION') -Encoding UTF8 -Raw).Trim()
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid client version' }
$desktop = Join-Path $PSScriptRoot "releases\$version\Rewire-Agent-v$version-Windows-x64.exe"
$base = 'http://192.168.1.11:47663'
function Get-RewireDesktop([string]$ExpectedVersion = $version) {
    Get-Process -Name 'Rewire-Agent*','rewire_agent*' -ErrorAction SilentlyContinue | Where-Object {
        $_.SessionId -eq [System.Diagnostics.Process]::GetCurrentProcess().SessionId -and
        $_.Path -and $_.MainModule.FileVersionInfo.ProductName -eq 'Rewire Agent' -and
        (!$ExpectedVersion -or $_.MainModule.FileVersionInfo.ProductVersion -eq $ExpectedVersion)
    }
}
function Invoke-RewireApi([string]$Path,[string]$Json) {
    $request = [System.Net.HttpWebRequest]::Create($base + $Path)
    $request.Proxy = $null
    $request.AllowAutoRedirect = $false
    $request.Timeout = 15000
    $request.ReadWriteTimeout = 15000
    if ($Json) {
        $request.Method = 'POST'
        $request.ContentType = 'application/json'
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($Json)
        $request.ContentLength = $bytes.Length
        $body = $request.GetRequestStream()
        try { $body.Write($bytes,0,$bytes.Length) } finally { $body.Dispose() }
    }
    $response = $request.GetResponse()
    try {
        $reader = [System.IO.StreamReader]::new($response.GetResponseStream(),[System.Text.Encoding]::UTF8)
        try { $reader.ReadToEnd() | ConvertFrom-Json } finally { $reader.Dispose() }
    } finally { $response.Dispose() }
}
if ($Action -eq 'eval') {
    if (!$Code) { throw 'Use -Code with eval' }
    $packet = @{jsonrpc='2.0';id=1;method='tools/call';params=@{name='rewire_eval';arguments=@{code=$Code}}}
    $response = Invoke-RewireApi '/mcp' (ConvertTo-Json $packet -Depth 6 -Compress)
    if ($response.error) { throw $response.error.message }
    if ($response.result.isError) { throw $response.result.content[0].text }
    $response.result.content[0].text
    return
}
if ($Action -eq 'stop') {
    $running = @(Get-RewireDesktop -ExpectedVersion '')
    $signal = Start-Process -WindowStyle Hidden -FilePath $desktop -ArgumentList '--exit' -PassThru
    if (!$signal.WaitForExit(50000) -or $signal.ExitCode) { throw 'Exit request failed' }
    foreach ($owner in $running) {
        if (!$owner.WaitForExit(22000)) { throw 'The agent has not exited' }
    }
    Write-Output 'Rewire agent stopped.'
    return
}
if ($Action -eq 'start') {
    $folder = Join-Path $env:LOCALAPPDATA 'Rewire'
    [System.IO.Directory]::CreateDirectory($folder) | Out-Null
    $initial = Start-Process -WindowStyle Hidden -FilePath $desktop -ArgumentList '--tray' -WorkingDirectory $folder -PassThru
    $deadline = [DateTime]::UtcNow.AddSeconds(45)
    do {
        Start-Sleep -Milliseconds 300
        if ($initial.HasExited -and $initial.ExitCode) { throw 'See %LOCALAPPDATA%\Rewire\startup-error.txt' }
        $remote = Invoke-RewireApi '/agent/status'
        # A later client may already own the tray. Wait for the handoff and registration.
        if ($remote.connected -and $remote.ready -and $remote.version -and
            [version]$remote.version -ge [version]$version) { break }
    } while ([DateTime]::UtcNow -lt $deadline)
    if (!$remote.connected -or !$remote.ready -or !$remote.version -or
        [version]$remote.version -lt [version]$version) {
        throw 'The agent has not finished starting. Check the running version and connection.'
    }
}
$remote = Invoke-RewireApi '/agent/status'
# A compatible agent can stay connected while a newer download is staged.
$reportedVersion = if ($remote.connected -and $remote.version) { $remote.version } else { $version }
$running = @(Get-RewireDesktop -ExpectedVersion $reportedVersion)
[PSCustomObject]@{
    ProcessId = ($running.Id -join ',')
    Connected = $remote.connected
    Agent = $remote.agent
    Version = $remote.version
    Ready = $remote.ready
    Busy = $remote.busy
}

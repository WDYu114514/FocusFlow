[CmdletBinding()]
param(
  [string]$Token = $env:FOCUSFLOW_BRIDGE_TOKEN,
  [string]$BindAddress = "127.0.0.1",
  [int]$Port = 17823,
  [int]$IdempotencySeconds = 120
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Runtime.WindowsRuntime

if ([string]::IsNullOrWhiteSpace($Token) -or $Token.Length -lt 16) {
  throw "A random access token of at least 16 characters is required. Pass -Token or set FOCUSFLOW_BRIDGE_TOKEN."
}
if ($BindAddress -ne "127.0.0.1" -and $BindAddress -ne "localhost") {
  throw "This bridge only binds to 127.0.0.1 or localhost."
}
if ($Port -lt 1024 -or $Port -gt 65535) {
  throw "Port must be between 1024 and 65535."
}
if ([System.Threading.Thread]::CurrentThread.GetApartmentState() -ne [System.Threading.ApartmentState]::STA) {
  throw "Run Windows PowerShell in STA mode: powershell.exe -NoProfile -STA -File FocusFlowQQBridge.ps1"
}

[Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager, Windows.Media.Control, ContentType = WindowsRuntime] | Out-Null

$script:AsTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
  $_.Name -eq "AsTask" -and
  $_.GetParameters().Count -eq 1 -and
  $_.GetParameters()[0].ParameterType.Name -eq "IAsyncOperation``1"
})[0]

function Await-WinRt($WinRtTask, $ResultType) {
  $asTask = $script:AsTaskGeneric.MakeGenericMethod($ResultType)
  $netTask = $asTask.Invoke($null, @($WinRtTask))
  $netTask.Wait(-1) | Out-Null
  $netTask.Result
}

function Get-MediaManager {
  Await-WinRt ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager]::RequestAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager])
}

function Get-QqSession {
  $manager = Get-MediaManager
  $manager.GetSessions() | Where-Object { $_.SourceAppUserModelId -match "(?i)QQMusic" } | Select-Object -First 1
}

function Get-SessionSnapshot {
  $session = Get-QqSession
  if (-not $session) {
    return [ordered]@{
      qqMusicFound = $false
      media = $null
    }
  }
  $properties = Await-WinRt ($session.TryGetMediaPropertiesAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties])
  $playback = $session.GetPlaybackInfo()
  $timeline = $session.GetTimelineProperties()
  $status = [string]$playback.PlaybackStatus
  return [ordered]@{
    qqMusicFound = $true
    media = [ordered]@{
      sourceAppId = $session.SourceAppUserModelId
      title = $properties.Title
      artist = $properties.Artist
      album = $properties.AlbumTitle
      status = $status
      playing = $status -eq "Playing"
      positionSeconds = [math]::Round($timeline.Position.TotalSeconds, 1)
      durationSeconds = [math]::Round($timeline.EndTime.TotalSeconds, 1)
      controls = [ordered]@{
        canPlay = [bool]$playback.Controls.IsPlayEnabled
        canPause = [bool]$playback.Controls.IsPauseEnabled
        canNext = [bool]$playback.Controls.IsNextEnabled
        canPrevious = [bool]$playback.Controls.IsPreviousEnabled
      }
    }
  }
}

function Test-BearerToken($AuthorizationHeader) {
  if ([string]::IsNullOrWhiteSpace($AuthorizationHeader)) { return $false }
  if (-not $AuthorizationHeader.StartsWith("Bearer ", [System.StringComparison]::Ordinal)) { return $false }
  $provided = $AuthorizationHeader.Substring(7)
  $left = [System.Text.Encoding]::UTF8.GetBytes($provided)
  $right = [System.Text.Encoding]::UTF8.GetBytes($Token)
  if ($left.Length -ne $right.Length) { return $false }
  $difference = 0
  for ($i = 0; $i -lt $left.Length; $i++) {
    $difference = $difference -bor ($left[$i] -bxor $right[$i])
  }
  return $difference -eq 0
}

function Test-Origin($Origin) {
  if ([string]::IsNullOrWhiteSpace($Origin)) { return $true }
  if ($Origin -eq "null") { return $true }
  return $Origin -match "^http://(127\.0\.0\.1|localhost)(:\d+)?$"
}

function Get-CorsOrigin($Origin) {
  if ([string]::IsNullOrWhiteSpace($Origin) -or $Origin -eq "null") { return "null" }
  return $Origin
}

function Send-HttpResponse($Stream, [int]$StatusCode, $Payload, [string]$Origin, [string]$ContentType = "application/json; charset=utf-8") {
  $reason = @{
    200 = "OK"; 204 = "No Content"; 400 = "Bad Request"; 401 = "Unauthorized";
    403 = "Forbidden"; 404 = "Not Found"; 405 = "Method Not Allowed";
    409 = "Conflict"; 413 = "Payload Too Large"; 429 = "Too Many Requests"
  }[$StatusCode]
  if (-not $reason) { $reason = "Response" }
  $bodyBytes = if ($null -eq $Payload) { [byte[]]@() } else { [System.Text.Encoding]::UTF8.GetBytes(($Payload | ConvertTo-Json -Depth 7 -Compress)) }
  $headers = New-Object System.Collections.Generic.List[string]
  $headers.Add("HTTP/1.1 $StatusCode $reason")
  $headers.Add("Content-Type: $ContentType")
  $headers.Add("Content-Length: $($bodyBytes.Length)")
  $headers.Add("Cache-Control: no-store")
  $headers.Add("Connection: close")
  $headers.Add("X-Content-Type-Options: nosniff")
  $headers.Add("Vary: Origin")
  if (-not [string]::IsNullOrWhiteSpace($Origin)) {
    $corsOrigin = Get-CorsOrigin $Origin
    $headers.Add("Access-Control-Allow-Origin: $corsOrigin")
    $headers.Add("Access-Control-Allow-Methods: GET, POST, OPTIONS")
    $headers.Add("Access-Control-Allow-Headers: Authorization, Content-Type, X-FocusFlow-Device")
    $headers.Add("Access-Control-Max-Age: 600")
  }
  $headerBytes = [System.Text.Encoding]::ASCII.GetBytes(($headers -join "`r`n") + "`r`n`r`n")
  $Stream.Write($headerBytes, 0, $headerBytes.Length)
  if ($bodyBytes.Length -gt 0) { $Stream.Write($bodyBytes, 0, $bodyBytes.Length) }
  $Stream.Flush()
}

function Read-HttpRequest($Stream) {
  $buffer = New-Object byte[] 8192
  $memory = New-Object System.IO.MemoryStream
  $headerEnd = -1
  while ($memory.Length -lt 65536) {
    $read = $Stream.Read($buffer, 0, $buffer.Length)
    if ($read -le 0) { break }
    $memory.Write($buffer, 0, $read)
    $bytes = $memory.ToArray()
    for ($i = 0; $i -le $bytes.Length - 4; $i++) {
      if ($bytes[$i] -eq 13 -and $bytes[$i + 1] -eq 10 -and $bytes[$i + 2] -eq 13 -and $bytes[$i + 3] -eq 10) {
        $headerEnd = $i
        break
      }
    }
    if ($headerEnd -ge 0) { break }
  }
  if ($headerEnd -lt 0) { throw "INVALID_HTTP" }
  $bytes = $memory.ToArray()
  $headerText = [System.Text.Encoding]::UTF8.GetString($bytes, 0, $headerEnd)
  $lines = $headerText -split "`r`n"
  if ($lines.Count -lt 1 -or $lines[0] -notmatch "^([A-Z]+) (\S+) HTTP/1\.[01]$") { throw "INVALID_HTTP" }
  $method = $Matches[1]
  $path = ($Matches[2] -split "\?")[0]
  $headers = @{}
  for ($i = 1; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match "^([^:]+):\s*(.*)$") {
      $headers[$Matches[1].ToLowerInvariant()] = $Matches[2].Trim()
    }
  }
  $contentLength = 0
  if ($headers.ContainsKey("content-length")) {
    [void][int]::TryParse($headers["content-length"], [ref]$contentLength)
  }
  if ($contentLength -lt 0 -or $contentLength -gt 65536) { throw "PAYLOAD_TOO_LARGE" }
  $bodyStart = $headerEnd + 4
  while ($bytes.Length -lt ($bodyStart + $contentLength)) {
    $read = $Stream.Read($buffer, 0, $buffer.Length)
    if ($read -le 0) { break }
    $memory.Write($buffer, 0, $read)
    $bytes = $memory.ToArray()
  }
  $body = ""
  if ($contentLength -gt 0) {
    $body = [System.Text.Encoding]::UTF8.GetString($bytes, $bodyStart, $contentLength)
  }
  return [pscustomobject]@{ Method = $method; Path = $path; Headers = $headers; Body = $body }
}

function ConvertTo-JsonResponse($Object) {
  $Object | ConvertTo-Json -Depth 7 -Compress
}

$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, $Port)
$commandTimes = New-Object System.Collections.Generic.Queue[datetime]
$idempotency = @{}

try {
  $listener.Start()
  Write-Host "FocusFlow QQ bridge listening on http://${BindAddress}:${Port}" -ForegroundColor Cyan
  Write-Host "Endpoint: /status (GET), /command (POST). Token is required and never logged." -ForegroundColor DarkGray
  Write-Host "Press Ctrl+C to stop." -ForegroundColor DarkGray

  while ($true) {
    $client = $listener.AcceptTcpClient()
    $client.ReceiveTimeout = 5000
    $client.SendTimeout = 5000
    $stream = $client.GetStream()
    $origin = ""
    try {
      $request = Read-HttpRequest $stream
      $origin = [string]$request.Headers["origin"]
      if (-not (Test-Origin $origin)) {
        Send-HttpResponse $stream 403 ([ordered]@{ ok = $false; error = "ORIGIN_REJECTED" }) $origin
        continue
      }
      if ($request.Method -eq "OPTIONS") {
        Send-HttpResponse $stream 204 $null $origin
        continue
      }
      if (-not (Test-BearerToken ([string]$request.Headers["authorization"]))) {
        Send-HttpResponse $stream 401 ([ordered]@{ ok = $false; error = "UNAUTHORIZED" }) $origin
        continue
      }
      if ($request.Method -eq "GET" -and $request.Path -eq "/status") {
        $snapshot = Get-SessionSnapshot
        Send-HttpResponse $stream 200 ([ordered]@{
          ok = $true
          app = "FocusFlowBridge"
          version = "1.0.0"
          time = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
          qqMusicFound = $snapshot.qqMusicFound
          media = $snapshot.media
        }) $origin
        continue
      }
      if ($request.Method -eq "POST" -and $request.Path -eq "/command") {
        $commandBody = $null
        try { $commandBody = $request.Body | ConvertFrom-Json } catch { $commandBody = $null }
        if ($null -eq $commandBody -or $commandBody.app -ne "FocusFlow") {
          Send-HttpResponse $stream 400 ([ordered]@{ ok = $false; error = "INVALID_COMMAND_SCHEMA" }) $origin
          continue
        }
        $allowed = @("play", "pause", "next", "previous")
        if ($allowed -notcontains [string]$commandBody.command) {
          Send-HttpResponse $stream 400 ([ordered]@{ ok = $false; error = "COMMAND_NOT_ALLOWED" }) $origin
          continue
        }
        $requestId = [string]$commandBody.requestId
        if ($requestId.Length -lt 4 -or $requestId.Length -gt 100) {
          Send-HttpResponse $stream 400 ([ordered]@{ ok = $false; error = "REQUEST_ID_REQUIRED" }) $origin
          continue
        }
        $now = Get-Date
        while ($commandTimes.Count -gt 0 -and ($now - $commandTimes.Peek()).TotalSeconds -gt 10) {
          [void]$commandTimes.Dequeue()
        }
        if ($commandTimes.Count -ge 20) {
          Send-HttpResponse $stream 429 ([ordered]@{ ok = $false; error = "RATE_LIMITED" }) $origin
          continue
        }
        $commandTimes.Enqueue($now)
        $cached = $idempotency[$requestId]
        if ($cached -and ($now - $cached.At).TotalSeconds -le $IdempotencySeconds) {
          Send-HttpResponse $stream $cached.Status $cached.Payload $origin
          continue
        }
        $session = Get-QqSession
        if (-not $session) {
          $payload = [ordered]@{ ok = $false; error = "QQ_MUSIC_NOT_FOUND"; requestId = $requestId }
          $idempotency[$requestId] = @{ At = $now; Status = 404; Payload = $payload }
          Send-HttpResponse $stream 404 $payload $origin
          continue
        }
        $playback = $session.GetPlaybackInfo()
        $command = [string]$commandBody.command
        if ($command -eq "play" -and -not $playback.Controls.IsPlayEnabled) {
          Send-HttpResponse $stream 409 ([ordered]@{ ok = $false; error = "PLAY_NOT_AVAILABLE"; requestId = $requestId }) $origin
          continue
        }
        if ($command -eq "pause" -and -not $playback.Controls.IsPauseEnabled) {
          Send-HttpResponse $stream 409 ([ordered]@{ ok = $false; error = "PAUSE_NOT_AVAILABLE"; requestId = $requestId }) $origin
          continue
        }
        if ($command -eq "next" -and -not $playback.Controls.IsNextEnabled) {
          Send-HttpResponse $stream 409 ([ordered]@{ ok = $false; error = "NEXT_NOT_AVAILABLE"; requestId = $requestId }) $origin
          continue
        }
        if ($command -eq "previous" -and -not $playback.Controls.IsPreviousEnabled) {
          Send-HttpResponse $stream 409 ([ordered]@{ ok = $false; error = "PREVIOUS_NOT_AVAILABLE"; requestId = $requestId }) $origin
          continue
        }
        $accepted = switch ($command) {
          "play" { Await-WinRt ($session.TryPlayAsync()) ([bool]) }
          "pause" { Await-WinRt ($session.TryPauseAsync()) ([bool]) }
          "next" { Await-WinRt ($session.TrySkipNextAsync()) ([bool]) }
          "previous" { Await-WinRt ($session.TrySkipPreviousAsync()) ([bool]) }
        }
        if (-not $accepted) {
          $payload = [ordered]@{ ok = $false; error = "MEDIA_COMMAND_REJECTED"; requestId = $requestId }
          $idempotency[$requestId] = @{ At = $now; Status = 409; Payload = $payload }
          Send-HttpResponse $stream 409 $payload $origin
          continue
        }
        Start-Sleep -Milliseconds 120
        $snapshot = Get-SessionSnapshot
        $payload = [ordered]@{
          ok = $true
          app = "FocusFlowBridge"
          version = "1.0.0"
          requestId = $requestId
          command = $command
          accepted = $true
          qqMusicFound = $snapshot.qqMusicFound
          media = $snapshot.media
          time = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
        }
        $idempotency[$requestId] = @{ At = $now; Status = 200; Payload = $payload }
        Send-HttpResponse $stream 200 $payload $origin
        continue
      }
      if ($request.Method -notin @("GET", "POST")) {
        Send-HttpResponse $stream 405 ([ordered]@{ ok = $false; error = "METHOD_NOT_ALLOWED" }) $origin
      } else {
        Send-HttpResponse $stream 404 ([ordered]@{ ok = $false; error = "NOT_FOUND" }) $origin
      }
    } catch {
      if ($_.Exception.Message -eq "PAYLOAD_TOO_LARGE") {
        Send-HttpResponse $stream 413 ([ordered]@{ ok = $false; error = "PAYLOAD_TOO_LARGE" }) $origin
      } else {
        Send-HttpResponse $stream 400 ([ordered]@{ ok = $false; error = "BAD_REQUEST" }) $origin
      }
    } finally {
      $stream.Dispose()
      $client.Dispose()
    }
  }
} finally {
  $listener.Stop()
}

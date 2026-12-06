$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Port = if ($env:PORT) { $env:PORT } else { '8080' }
$env:PORT = $Port
$env:HOST = '127.0.0.1'
& (Join-Path $PSScriptRoot 'start.ps1') | Out-Host
try {
  $uri = "http://127.0.0.1:$Port/"
  $ready = $false
  for ($i = 0; $i -lt 20 -and -not $ready; $i++) {
    try { $probe = (& curl.exe -sS --max-time 3 $uri 2>$null); if ($LASTEXITCODE -eq 0 -and $probe) { $ready = $true } } catch {}
    if (-not $ready) { Start-Sleep -Milliseconds 250 }
  }
  if (-not $ready) { throw 'server did not become ready' }
  $info = ((& curl.exe -sS --max-time 3 $uri) | ConvertFrom-Json)
  if ($info.name -ne 'lunet-tavily-mcp-demo') { throw 'unexpected server info response' }
  $body = '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"windows-test","version":"1"}}}'
  $initPath = Join-Path $Root '.tmp\mcp-init.json'
  [IO.File]::WriteAllText($initPath, $body, (New-Object Text.UTF8Encoding($false)))
  $response = (& curl.exe -sS --max-time 3 -D - -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' --data-binary "@$initPath" "http://127.0.0.1:$Port/mcp") -join "`n"
  $headerMatch = [regex]::Match($response, '(?im)Mcp-Session-Id:\s*([^\s\r\n]+)')
  if ($LASTEXITCODE -ne 0 -or -not $headerMatch.Success -or $response -notmatch '200 OK') { throw 'MCP initialize failed' }
  $session = $headerMatch.Groups[1].Value
  $list = '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}'
  $listPath = Join-Path $Root '.tmp\mcp-list.json'
  [IO.File]::WriteAllText($listPath, $list, (New-Object Text.UTF8Encoding($false)))
  $listed = (& curl.exe -sS --max-time 3 -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' -H "Mcp-Session-Id: $session" --data-binary "@$listPath" "http://127.0.0.1:$Port/mcp") -join "`n"
  if ($LASTEXITCODE -ne 0 -or $listed -notmatch 'tavily-search') { throw 'tools/list failed' }
  $python = $null
  foreach ($candidate in @('python','python3')) { $cmd = Get-Command $candidate -ErrorAction SilentlyContinue; if ($cmd -and $cmd.Source -notlike '*WindowsApps*') { & $candidate --version *> $null; if ($LASTEXITCODE -eq 0) { $python = $candidate; break } } }
  if ($python) { & $python (Join-Path $Root 'test\test_framing_http.py'); if ($LASTEXITCODE -ne 0) { throw 'HTTP framing tests failed' } } else { Write-Warning 'Python 3 not found; framing test skipped.' }
  Write-Output 'PASS: Windows server and MCP checks'
} finally {
  & (Join-Path $PSScriptRoot 'stop.ps1') | Out-Host
}

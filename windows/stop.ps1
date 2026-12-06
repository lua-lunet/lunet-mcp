$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$PidFile = Join-Path $Root '.tmp\lunet-mcp.pid'
if (Test-Path -LiteralPath $PidFile) {
  $id = [int](Get-Content -Raw $PidFile)
  Stop-Process -Id $id -Force -ErrorAction SilentlyContinue
  Move-Item -LiteralPath $PidFile -Destination (Join-Path $Root '.tmp\lunet-mcp.pid.stopped') -Force
  Write-Output "Stopped lunet-mcp PID $id"
} else { Write-Output 'No recorded lunet-mcp process.' }

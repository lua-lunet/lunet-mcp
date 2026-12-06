param([switch]$Verbose)
$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent $PSScriptRoot
$Version = if ($env:LUNET_VERSION) { $env:LUNET_VERSION } else { 'v0.21.6' }
$Port = if ($env:PORT) { $env:PORT } else { '8080' }
$Bin = Join-Path $Root ".lunet\$Version\lunet-run.exe"
if (-not (Test-Path -LiteralPath $Bin)) { throw "Lunet runtime not found at $Bin. Run windows\package.ps1 or download a release ZIP." }
$logDir = Join-Path $Root '.tmp\logs'
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$log = Join-Path $logDir (Get-Date -Format 'yyyyMMdd_HHmmss')
New-Item -ItemType Directory -Force -Path $log | Out-Null
$args = @('app\main.lua')
if ($Verbose) { $args += '--verbose' }
$proc = Start-Process -FilePath $Bin -ArgumentList $args -WorkingDirectory $Root -PassThru -RedirectStandardOutput (Join-Path $log 'server.out.log') -RedirectStandardError (Join-Path $log 'server.err.log') -WindowStyle Hidden
Set-Content -LiteralPath (Join-Path $Root '.tmp\lunet-mcp.pid') -Value $proc.Id
Write-Output "lunet-mcp started (PID $($proc.Id)) at http://127.0.0.1:$Port"

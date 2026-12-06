# Windows

The release ZIP contains the Lunet `v0.21.6` runtime and this demo. Windows
amd64 is the supported native target. Keep the extracted directory intact;
the scripts resolve the runtime relative to the repository root.

## Prerequisites

PowerShell 7 or Windows PowerShell 5.1, Python 3 (for framing tests), and
`curl.exe` from Windows 10 or later. `TAVILY_API_KEY` is optional for health,
MCP initialize, and tool-list checks; it is required only to call Tavily.

## Scripts

- `start.ps1` starts the server on loopback, default port 8080.
- `stop.ps1` stops only the process recorded by this checkout.
- `test.ps1` starts a temporary server, checks the info endpoint, performs MCP
  initialize and tools/list, and runs the HTTP framing regression tests.
- `package.ps1` creates a local release-shaped ZIP after fetching the pinned
  runtime. CI uses the same layout and smoke checks.

Run from the extracted repository directory:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
& .\windows\test.ps1
& .\windows\start.ps1
```

All server binds default to `127.0.0.1`. Set `PORT` or `HOST` in `.env` for a
different development port or explicitly requested local interface.

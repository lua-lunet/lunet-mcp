# Windows

发布 ZIP 包含 Lunet `v0.21.6` 运行时和此示例。Windows amd64 是支持的原生
目标。请保持解压目录结构不变；脚本会相对于仓库根目录定位运行时。

## 前置条件

PowerShell 7 或 Windows PowerShell 5.1、Python 3（用于 framing 测试）以及
Windows 10 及以上自带的 `curl.exe`。健康检查、MCP 初始化和工具列表检查不
需要 `TAVILY_API_KEY`；只有真正调用 Tavily 时才需要它。

## 脚本

- `start.ps1` 在 loopback 上启动服务，默认端口为 8080。
- `stop.ps1` 只停止本 checkout 记录的进程。
- `test.ps1` 启动临时服务，检查信息端点，执行 MCP initialize 和 tools/list，
  并运行 HTTP framing 回归测试。
- `package.ps1` 获取固定版本运行时后生成本地 release 格式 ZIP。CI 使用相同
  的布局和 smoke 检查。

在解压后的仓库目录运行：

```powershell
Set-ExecutionPolicy -Scope Process Bypass
& .\windows\test.ps1
& .\windows\start.ps1
```

所有服务默认绑定 `127.0.0.1`。可以在 `.env` 中设置 `PORT` 或 `HOST` 用于本地
开发，但只有在明确请求时才使用其他本地接口。

# Windows 手动多开 Codex 桌面 App

> 官方 Codex Windows 桌面 App 目前**不原生支持多开**，本仓库的「Codex 多开助手」也**还没出 Windows 版**（见 issue #2）。
> 这里提供一个手动脚本，复刻 macOS 版的核心原理：每个实例使用独立的 `CODEX_HOME` 和 `--user-data-dir`，从而彼此隔离、可同时运行。

## 原理

| 隔离项 | 作用 |
| --- | --- |
| `CODEX_HOME` | 每个实例独立的配置目录（`config.toml`、`auth.json`、会话）。默认是 `%USERPROFILE%\.codex`。 |
| `--user-data-dir` | 每个实例独立的应用数据目录。Electron 的单实例锁绑在此目录上，换目录即可开第二个窗口。 |

## 使用

1. 确认 `Codex.exe` 路径：开始菜单搜 **Codex** → 右键 → **打开文件位置** → 右键快捷方式 → **属性** → 看「目标」。
   常见位置：`%LOCALAPPDATA%\Programs\codex\Codex.exe`。
2. 在 PowerShell 中运行（脚本会自动探测常见路径；探测不到时用 `-CodexExe` 指定）：

   ```powershell
   .\codex-launch.ps1 -Profile work
   .\codex-launch.ps1 -Profile personal
   ```

3. 每个实例第一次打开需**各自登录一次**，之后即为两个互不干扰的窗口。

隔离目录创建在 `%USERPROFILE%\CodexProfiles\<Profile>\` 下。

## 如果第二个窗口开不起来

若再次点击只是激活已有窗口，说明该版本的单实例锁不是绑在 `--user-data-dir` 上（可能用了全局 mutex）。兜底方案：

- 用**第二个 Windows 用户账号**各跑一个；
- 或用 **Windows Sandbox** 隔离运行。

## WSL 模式

WSL 里默认使用 Linux home，需要单独设置 `CODEX_HOME`，例如指向 Windows 侧：

```bash
export CODEX_HOME=/mnt/c/Users/<你的用户名>/CodexProfiles/work/codex-home
```

## 参考

- [Windows – Codex app (OpenAI)](https://developers.openai.com/codex/app/windows)
- [Feature request: Allow multiple instances](https://community.openai.com/t/feature-request-allow-multiple-instances/1379340)

# 自动签到工具

Kesini 抽卡站多账号自动签到工具。

## 功能特性

- 支持多账号，独立浏览器配置文件隔离
- 自动每日签到
- 截图保存验证
- 智能检测已签到状态

## 环境要求

- Windows PowerShell 5.1+
- [agent-browser](https://github.com/nicholasoxford/agent-browser) CLI 工具

安装 agent-browser：

```powershell
npm install -g agent-browser
```

## 项目结构

```
autoSign/
├── login.ps1          # 首次登录脚本
├── sign-in.ps1        # 单账号签到脚本
├── sign-all.ps1       # 批量签到脚本
├── create-task.ps1    # 创建 Windows 定时任务
├── profiles/          # 浏览器配置文件存储
│   ├── account1/      # 账号1配置
│   └── account2/      # 账号2配置
└── screenshots/       # 签到截图保存目录
```

## 使用方法

### 第一步：添加新账号

编辑 `login.ps1` 和 `sign-in.ps1`，在 `ValidateSet` 中添加新账号名：

```powershell
[ValidateSet("account1", "account2", "account3")]
```

创建配置目录：

```powershell
mkdir profiles\account3
```

### 第二步：登录（仅首次）

为每个账号运行登录脚本：

```powershell
.\login.ps1 -Account account1
.\login.ps1 -Account account2
```

浏览器窗口会自动打开，登录网站后，在终端按任意键保存登录状态。

### 第三步：每日签到

**单账号签到：**

```powershell
.\sign-in.ps1 -Account account1
```

**批量签到：**

```powershell
.\sign-all.ps1
```

## 自动化配置

### Windows 任务计划程序

**方法一：使用提供的脚本（推荐）**

```powershell
.\create-task.ps1
```

此脚本会创建名为 "AutoSignIn" 的每日定时任务，在每天 8:00 自动运行。

**方法二：通过 GUI 手动创建**

1. 按 `Win + R`，输入 `taskschd.msc` 打开任务计划程序
2. 右侧点击 **"创建基本任务"**
3. 配置向导：
   - **名称**：Auto Sign-in
   - **触发器**：每天
   - **时间**：08:00（根据需要调整）
   - **操作**：启动程序
   - **程序**：`powershell.exe`
   - **参数**：`-ExecutionPolicy Bypass -File "D:\TraePro\autoSign\sign-all.ps1"`

**管理定时任务：**

```powershell
# 查看任务状态
Get-ScheduledTask -TaskName "AutoSignIn"

# 手动运行任务
Start-ScheduledTask -TaskName "AutoSignIn"

# 禁用任务
Disable-ScheduledTask -TaskName "AutoSignIn"

# 启用任务
Enable-ScheduledTask -TaskName "AutoSignIn"

# 删除任务
Unregister-ScheduledTask -TaskName "AutoSignIn" -Confirm:$false
```

### WSL/Linux Cron

```bash
0 8 * * * powershell.exe -ExecutionPolicy Bypass -File "/mnt/d/TraePro/autoSign/sign-all.ps1"
```

## 配置参数

| 参数 | 说明 | 默认值 |
|------|------|--------|
| URL | 目标网站地址 | https://card-game.yuimeta.com/draw |
| ProfilesDir | 浏览器配置目录 | ./profiles |
| ScreenshotsDir | 截图保存目录 | ./screenshots |

## 常见问题

**元素未找到错误：**
- 网站可能已更新，使用 `--headed` 参数调试
- 检查今日是否已签到

**配置文件被忽略警告：**
- 先关闭现有浏览器会话：`agent-browser close`

**登录状态未保存：**
- 确保登录后在终端按了任意键
- 检查配置目录权限

## 许可证

MIT

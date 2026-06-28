# Windows 版 · Claude Code + DeepSeek 保姆安装教程

> 💡 **更省心的方法**：如果你拿到的是安装包 zip，解压后双击 `开始安装.html`，页面会自动识别系统并指引你。**双击一个文件 3 分钟搞定**，不需要看这篇长教程。
>
> 下面是一步步手动操作的详细教程（适合想搞清楚每步在干嘛的人）。全程约 **30–40 分钟**。
> **不需要买 Claude 会员**——Claude Code 软件免费，算力用你充值的 DeepSeek。任何一步看不懂，**截图问 AI 或问小富**。

---

## 开始前，准备这几样

- [ ] 一台 **Windows 10（1809 以上）或 Windows 11** 电脑
- [ ] 一个**手机号**（注册 DeepSeek 用）
- [ ] **身份证**（DeepSeek 实名认证用，最容易卡在这）
- [ ] **支付宝或微信**（DeepSeek 充值用，最低充 1 元）
- [ ] 能上外网的网络环境

> 💡 **划重点：本教程不需要你买 Claude 会员、不用月付 $20。** Claude Code 这个软件本身免费下载，干活的"算力"由你充值的 DeepSeek 提供，很便宜。
> （以后若想用 Claude 官方最强的模型，可以另外买 Pro 订阅、用官方账号登录——见文末附录，**不是必需**。）

> 💡 **两条路你先选一条**：
> - **想省钱、正经用（推荐）** → 走【阶段一·A 命令行版】+【阶段二、三 接 DeepSeek】+【阶段四 启动】。**全程不需要 Claude 会员。**
> - **怕命令行、只想最快试试** → 走【阶段一·B 桌面 App】，用官方账号登录（这条路**需要 Claude 会员**）。

---

## 先把几个常见问题说清楚

- **Windows 必须装在 C 盘吗？** 不必须。命令行版默认装在当前用户目录，通常是 `C:\Users\你的名\`；如果你的 Windows 用户目录本来在 D 盘，它会跟随 `%USERPROFILE%` 到 D 盘。教程不建议新手手动改安装盘。
- **下载安装到哪里？** Claude Code 本体在 `%USERPROFILE%\.local\bin\claude.exe`；配置、心法、记忆在 `%USERPROFILE%\.claude\`。
- **不会打开 PowerShell 怎么办？** 点左下角开始菜单 → 直接输入 `PowerShell` → 点 **Windows PowerShell**。看到开头是 `PS C:\Users\...>` 就对了，不要用 CMD。
- **默认有记忆上下文吗？** 一键包会装好 `CLAUDE.md`、`MEMORY.md` 和自动注入 hook；刚安装时记忆是空的，你说「记住：xxx」之后才会写入。
- **Flash 还是 Pro？** 一键包默认日常走 **DeepSeek Flash**；输入 `/model opus` 才切到 **DeepSeek Pro**。手动 CC Switch 路线也建议默认选 Flash，难活再换 Pro。
- **网络不好怎么办？** 安装包不内置 Claude Code，本体会从 `claude.ai` 官方下载。脚本会自动重试 3 次；还失败就换手机热点 / 换网络 / 开代理，确认浏览器能打开 `https://claude.ai` 后再双击。重复运行是安全的，已装好的部分会跳过。

---

# 阶段一：装好 Claude Code（软件本体，免费）

## A. 命令行版（推荐，能接 DeepSeek 省钱）

### 1. 打开 PowerShell（不是 CMD）

- 点屏幕左下角**开始菜单** → 直接键盘打 `PowerShell` → 点出现的 **Windows PowerShell**。
- 认准：窗口里提示符是 **`PS C:\Users\你的名字>`**，开头有 **`PS`** 才对。
- 如果你走一键安装包，双击 `安装-Windows.bat` 会自动弹出 PowerShell；以后要手动启动 Claude Code 时，再按这里的方法打开 PowerShell。

> 🖼️【截图1】PowerShell 窗口，提示符显示 `PS C:\Users\...>`
> 来源：本地待补（你装的时候顺手截一张）

> ⚠️ **最常见的搞错**：开头没有 `PS` 的是 CMD，不是 PowerShell，下一步命令会失败。

### 2. 粘贴这一行命令，回车

```powershell
irm https://claude.ai/install.ps1 | iex
```

- 在 PowerShell 里**右键**就是粘贴，然后按**回车**。
- 它会自动下载安装，等它跑完（出现一堆白字是正常的）。
- **不需要**管理员权限、**不需要**装 Node.js、**不需要** WSL。

> 🖼️【截图2】命令跑完、显示安装成功的画面
> 来源：本地待补

### 3. ★关键：关掉 PowerShell，重新打开一个

安装改了系统路径，**必须关掉当前窗口、重新开一个 PowerShell**，新窗口才认得 `claude` 命令。

> ⚠️ **90% 的"装完用不了"都卡在这**：没重开窗口。务必关掉重开。

### 4. 验证装好了

在**新**的 PowerShell 里打：

```powershell
claude --version
```

看到一串版本号（如 `2.1.x`）就成功了。

> 如果报 **`claude is not recognized`（无法识别）**：八成是路径没刷新 → 再关掉重开一次窗口；还不行就打 `claude doctor` 看诊断，或截图发小富。

➡️ 软件装好了，但**先别启动**——先去【阶段二】把 DeepSeek 接上（走 DeepSeek 不需要 Claude 会员）。

---

## B. 桌面 App 版（最简单，但需要 Claude 会员）

1. 用浏览器打开官方下载页：**https://claude.com/download**
2. 下载 **Windows** 版安装包，双击安装。
3. 打开后用 **Claude 账号登录**（需 Pro/Max 会员），全程图形界面，不碰命令行。

![Claude 官方下载页](../images/claude-download.png)

> 🖼️ Claude 官方下载页（claude.com/download）——选 Windows 版下载

> ⚠️ 桌面 App 用着最省事，但**它走的是官方账号、需要会员**；而且接 DeepSeek 省钱（阶段二、三）主要针对命令行版。**想免会员省钱，请走 A。**

---

# 阶段二：注册 DeepSeek + 拿 API Key + 充值

> 这一阶段是"算力来源"：注册 DeepSeek、拿到一串叫 API Key 的密钥、充一点钱。
> 这串 key 接上 Claude Code 后，你就**不需要 Claude 会员**了。

### 1. 进开放平台注册

- 浏览器打开 **https://platform.deepseek.com**（或从 https://www.deepseek.com 右上角点「API 开放平台」）。
- 用**手机号**或**微信扫码**注册/登录。

![DeepSeek 开放平台登录页](../images/deepseek-login.png)

> 🖼️ DeepSeek 开放平台登录页（platform.deepseek.com）——手机号或微信登录

### 2. ★实名认证（最容易卡在这）

- 登录后，找到 **「用量信息」** 页面 → 点 **「去认证」**。
- 填**真实姓名 + 身份证号**，提交。
- **不实名就不能充值、不能用**，所以这步必须做。

> 🖼️【截图5】实名认证页面
> 来源：本人补拍（登录后页面，小富抓不到）

### 3. ★创建 API Key（只显示一次，立刻存好）

- 左侧菜单点 **「API Keys」** → 点 **「创建 API Key」** → 起个名字（如 `我的Claude`）。
- 生成后是一长串 `sk-` 开头的字符。**马上整段复制，存到安全的地方**（比如自己的备忘录）。

> ⚠️ **它只显示这一次！** 关掉就再也看不到了，丢了只能重建。
> ⚠️ 这串 key = 你充的钱的钥匙，**绝不发群、不截图给别人**。

> 🖼️【截图6】创建 API Key、显示密钥的画面（密钥部分打码）
> 来源：本人补拍（登录后页面）

### 4. 充值（最低 1 元）

- 找到 **「充值」**，用支付宝/微信充值，**先充 1–10 元试试**就够。
- 建议同时开 **「余额预警」**，万一 key 泄露损失可控。

> 🖼️【截图7】充值页面
> 来源：本人补拍（登录后页面）

> 💡 别担心贵：日常用便宜模型，几块钱能用很久。用量大了再说。

---

# 阶段三：装 CC Switch + 接上 DeepSeek

> CC Switch 是个小软件，帮你把 DeepSeek 的 key 接到 Claude Code 上，点一下就切，不用手改配置。
> 原理：它在底层帮你把 Claude Code 的请求地址和密钥换成 DeepSeek 的——所以你不用登录 Claude、不用会员。

### 1. 下载安装 CC Switch

- 浏览器打开下载页：**https://github.com/farion1231/cc-switch/releases**
- 找最新版本，下载 Windows 的 **`.msi`** 安装包（名字像 `CC-Switch-xxx-Windows.msi`）。
- 双击安装，打开它。

![CC Switch Releases 下载页](../images/ccswitch-releases.png)

> 🖼️ CC Switch 的 GitHub Releases 页——下拉到该版本的 Assets 下载（Windows 选 .msi）

### 2. ★添加 DeepSeek（注意端点要带 /anthropic）

- 在 CC Switch 里，确认当前管理的应用是 **Claude Code**。
- 点右上角 **「+」** 添加供应商 → 在「预设」里选 **DeepSeek**。
- **★最关键的一步**：「端点地址 / Base URL」**必须是这个**（末尾不要加斜杠）：

```
https://api.deepseek.com/anthropic
```

  CC Switch 里若有 DeepSeek 预设，选预设后**确认**端点是上面这个；没有预设就选「自定义供应商」手动填。

- 「API Key」**粘贴你阶段二存的那串 `sk-...`**。
- 模型名：点输入框旁的 **「获取模型」**（下载图标）自动拉取；推荐默认选 `deepseek-v4-flash`（便宜、够日常用）。遇到难活/长文/重要判断，再换 `deepseek-v4-pro`；如果列表里有 `deepseek-v4-pro[1m]`，长文可选它。
- 点 **「添加」**。

> 🖼️【截图9】CC Switch 添加 DeepSeek 供应商的表单（端点已改为 /anthropic）
> 来源：本人补拍（软件内界面）

> ⚠️ **全教程最容易错的就是这个端点**：必须是 `https://api.deepseek.com/anthropic`，少了 `/anthropic` 就报错连不上。

### 3. 启用切换

- 在列表里选中刚加的 **DeepSeek** → 点 **「启用」**（或在系统托盘的 CC Switch 图标里直接点 DeepSeek）。
- Claude Code 较新版本**无需重启**即可生效；保险起见可关掉 Claude Code 重开。

> 🖼️【截图10】CC Switch 已启用 DeepSeek 的状态
> 来源：本人补拍

---

# 阶段四：启动 & 验证（走 DeepSeek，不用登录 Claude）

### 1. 启动（两种方式都行）

- **方式一（最省心）**：在 CC Switch 界面里点 **「打开终端」/「在终端启动」**，它直接开一个已接好 DeepSeek 的终端。
- **方式二**：自己打开 PowerShell 跑 `claude`——阶段三点「启用」后，配置已写进电脑，**任意终端跑 `claude` 都生效**。

```powershell
cd ~
claude
```

因为接了 DeepSeek 的 key，**不需要登录 Claude 账号、不需要会员**，直接能用；看到 `>` 提示符就能打中文。

> 🖼️【截图11】Claude Code 启动后的对话界面（出现 `>` 提示符）
> 来源：本地待补

### 2. ★验证确实走了 DeepSeek（最准一招）

进去后打一行：

```
/status
```

看 **base URL 是不是 `https://api.deepseek.com/anthropic`**、模型是不是 deepseek 系列。是 → 成功接上了。若你用一键包安装，默认模型应是 `deepseek-v4-flash`；输入 `/model opus` 会切到 Pro 档。
（若 base URL 还是官方 `api.anthropic.com` → 见下方故障表。）

### 3. 随便聊一句

打「你好，用一句话介绍你自己」，能正常回答就全部跑通了。

---

# 出问题怎么办（故障速查）

| 现象 | 怎么办 |
|---|---|
| `claude is not recognized` | 关掉 PowerShell 重开；还不行打 `claude doctor` |
| 装命令报 `'irm' 不是命令` | 你开的是 CMD 不是 PowerShell，换 PowerShell |
| 下载 Claude Code 很慢 / 失败 | 换手机热点 / 换网络 / 开代理，确认浏览器能打开 `https://claude.ai` 后重跑；重复运行安全，已装好的会跳过 |
| `/status` 里 base URL 还是 `api.anthropic.com` | 没切过来：① 确认 CC Switch 里 DeepSeek 已「启用」；② 关掉当前 `claude` 重开（已开的会话不会重读配置）；③ 若 CC Switch 设置里有「本地路由 / 代理 (Local Proxy)」开关，打开它再重开 |
| 报错连不上 | 端点是否 `https://api.deepseek.com/anthropic`（末尾别加斜杠，少 `/anthropic` 最常见）；key 贴全没、充值没 |
| 提示余额不足 / 报 402 | 去 DeepSeek 充值 |
| 启动时它要我登录 Claude 账号 | DeepSeek 没接上 → 回阶段三检查端点/key/启用 |
| 完全不知道咋回事 | **截图发小富**，或把报错复制给 AI 问 |

---

# 附录一：想用 Claude 官方账号（需会员，可选）

如果你想用 Claude 官方最强的模型（不接 DeepSeek）：

1. 先去 https://claude.ai/upgrade 用谷歌邮箱买 **Pro（约 $20/月）**。
2. 在 CC Switch 里切回官方那张卡（或先别装 CC Switch）。
3. 启动 `claude`，第一次会弹浏览器，选 **"Log in with Anthropic Account"** 登录授权。

> 官方账号和 DeepSeek 可以都配好，用 CC Switch 一键切：写长文/难活切官方最强，日常活切 DeepSeek 省钱。

# 附录二：卸载 / 重装

```powershell
# 卸载 Claude Code（命令行版）
Remove-Item -Path "$env:USERPROFILE\.local\bin\claude.exe" -Force
Remove-Item -Path "$env:USERPROFILE\.local\share\claude" -Recurse -Force
```

CC Switch 在「设置 → 应用」里正常卸载即可。

---

**装完别停在这**——接着看心法讲义《把 AI 用顺》，学怎么把它真正用出价值。

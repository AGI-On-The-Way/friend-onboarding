# 给朋友的 Claude Code 上手包

> 一套"从零到用顺"的保姆级材料。让你几分钟装好、还自带一套好用的 AI 工作心法。
> 整理人：小富。

## 这个包里有什么

| 文件 / 目录 | 是什么 |
|---|---|
| **`installer/`** | ★ 一键脚本（双击装好 Claude Code + DeepSeek + 心法 + 自动更新），**最省心** |
| `windows/install-windows.md` | Windows 详细图文教程（想自己一步步手动装的人看） |
| `mac/install-mac.md` | Mac 详细图文教程 |
| `installer/把AI用顺-心法讲义.html` | 《把 AI 用顺》心法讲义（**双击浏览器打开**，给人读的） |
| `PUBLISH.md` | 小富发布新版时看的步骤 |

## 两种装法，挑一个

**路线 A（推荐 · 最省心）—— 一键脚本**
1. 优先拿小富本地生成的 **离线大包** `claude-deepseek-offline-installer.zip`（内置 Mac/Windows Claude Code 官方 npm 原生包，不需要访问 `claude.ai`）。
2. 如果只是自己有代理测试，也可以下载在线小包：[`claude-deepseek-installer.zip`](https://github.com/AGI-On-The-Way/friend-onboarding/raw/main/claude-deepseek-installer.zip)。
3. 解压安装包后，先双击根目录的 **`开始安装.html`**。
4. 按页面指引注册 DeepSeek、拿一个 key，再双击对应脚本：**Mac 双击 `install.command`，Windows 双击 `安装-Windows.bat`**。
5. 按提示粘贴 key → 自动装好 → 直接用。连 CC Switch 都不用装。
6. 装好后 Claude Code **每次启动自动检查**小富有没有出新版心法，有就提醒你。

**路线 B（想自己一步步来）—— 跟图文教程手动装**
- Windows 看 `windows/install-windows.md`，Mac 看 `mac/install-mac.md`。
- 会用到 CC Switch（图形界面切换模型），步骤多但每步有图。

## 都不需要 Claude 会员

Claude Code 软件**免费**。干活的"算力"用你充值的 **DeepSeek**（便宜，几块钱用很久），所以**不用月付 $20 订阅 Claude**。（想用 Claude 官方最强模型才需会员，见教程附录。）

## 朋友最容易问的 5 个问题

- **Windows 必须装 C 盘吗？** 不必须。脚本装在当前 Windows 用户目录下，通常是 `C:\Users\你的名\`；如果你的用户目录本来在 D 盘，它也会跟着去 D 盘。脚本不提供手动选安装盘，新手按默认最稳。
- **下载/安装后文件放哪？** Claude Code 本体在 Mac `~/.local/bin/claude`，Windows `%USERPROFILE%\.local\bin\claude.exe`；配置、心法、记忆在 Mac `~/.claude/`，Windows `%USERPROFILE%\.claude\`。
- **Windows 怎么打开 PowerShell？** 点左下角开始菜单，直接打 `PowerShell`，点 **Windows PowerShell**。看到窗口开头是 `PS C:\Users\...>` 就对了。
- **默认有记忆上下文吗？** 有。安装包会放好 `CLAUDE.md`、`MEMORY.md` 和自动注入 hook；刚装好时记忆是空的，你以后对 AI 说「记住：xxx」才会写进去。
- **默认是 Flash 还是 Pro？** 一键脚本默认日常走 **DeepSeek Flash**，便宜；输入 `/model opus` 才切到 **DeepSeek Pro**，适合难活、长文和重要判断。
- **网络不好怎么办？** 发朋友时用离线大包。脚本会优先从包内 `claude-code-cache/` 安装 Claude Code，不需要访问 `claude.ai`；只有在线小包或当前平台不在缓存里时，才回退到官方联网下载。

## 这个包的灵魂：心法层

一键脚本会顺手把一个 `CLAUDE.md`（小富的 AI 使用心法）装进你的 `~/.claude/`。装好后你的 AI **从第一天起就自带这套方法**：结论先行、把它当实习生、大事拆小步、不懂就问、不设限 + 小心求证……

小富会**持续打磨**这个心法层——每次你打开 Claude Code，它会自动检查有没有新版。有更新时 Claude 会在对话开头提醒你，说一句"帮我更新"就行。也可以随时双击 `update.command`（Mac）或 `更新-Windows.bat`（Windows）手动更新。

## 目录结构

```
friend-onboarding/
├── README.md                   ← 本文件（入口）
├── build.sh                    ← 一键打包（小富用）
├── build/md2html.py            ← md→html 转换器
├── PUBLISH.md                  ← 发布新版步骤
├── installer/                  ← 一键脚本（打包这个给朋友）
│   ├── 开始安装.html            ← 朋友解压后第一入口（打包时放到 zip 根目录）
│   ├── install.command         ← Mac 一键安装（双击）
│   ├── install.ps1             ← Windows 安装逻辑
│   ├── 安装-Windows.bat         ← Windows 一键安装（双击）
│   ├── update.command          ← Mac 更新心法（双击）
│   ├── update.ps1              ← Windows 更新逻辑
│   ├── 更新-Windows.bat         ← Windows 更新心法（双击）
│   ├── check-update.*          ← 自动版本检测（SessionStart hook 调）
│   ├── inject-memory.*         ← 记忆注入（SessionStart hook 调）
│   ├── auto-memory.*           ← 记忆臃肿提醒（Stop hook 调）
│   ├── claude-md-template.md   ← 心法层（自动装进 ~/.claude/CLAUDE.md）
│   ├── 快速上手-3分钟.md        ← 快速入门源文件
│   ├── 快速上手-3分钟.html      ← ★ 双击浏览器看
│   ├── 把AI用顺-心法讲义.md     ← 心法讲义源文件
│   └── 把AI用顺-心法讲义.html   ← ★ 双击浏览器看
├── windows/install-windows.md  ← Windows 图文教程
├── mac/install-mac.md          ← Mac 图文教程
└── images/                     ← 教程用的公开页截图
```

## 小富的工作流

```bash
# 改完心法后
bash build.sh           # 生成新版 zip（含 html）
bash build-offline.sh   # 生成离线大包（内置 Mac/Windows Claude Code 官方 npm 原生包）
rsync -a ./ ~/Desktop/friend-onboarding-release/ --exclude .git --exclude .claude --exclude .hermes
cd ~/Desktop/friend-onboarding-release
git add . && git commit -m "Release v1.x"
git tag v1.x && git push && git push origin v1.x
# 朋友下次打开 Claude Code → 自动感知 → 一键更新
```

完整发布步骤看 `PUBLISH.md`。注意：本目录在 `~/AI` monorepo 里，**不要直接把整个 git root 推到公开 GitHub**；发布要用干净导出目录。

## ⚠️ 安全提醒（务必转达朋友）

- **API Key = 你充值的钱的钥匙**。只存自己电脑，绝不发群、不截图给不信任的人。
- DeepSeek 充值建议**用多少充多少 + 开余额预警**，万一 key 泄露损失可控。
- 不确定的操作，先问 AI 或问小富，别瞎点"确定"。

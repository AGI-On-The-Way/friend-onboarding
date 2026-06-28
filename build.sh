#!/bin/bash
# ============================================================
#  build.sh — 重建 claude-deepseek-installer.zip
#  用法: bash build.sh
#  做四件事:
#   1. 清理 macOS 垃圾文件
#   2. md → html 转换（给人读的）
#   3. 校验必要文件是否齐全
#   4. 打包 installer/ 为 zip（UTF-8 文件名，Win/Mac 正确解开）
# ============================================================
set -euo pipefail
cd "$(dirname "$0")"

ZIP_NAME="claude-deepseek-installer.zip"
INSTALLER_DIR="installer"
MD2HTML="build/md2html.py"
INCLUDE_CLAUDE_CACHE="${INCLUDE_CLAUDE_CACHE:-0}"

# —— 需要转 html 的 md 文件（给人读的） ——
MD_TO_HTML=(
  "快速上手-3分钟"
  "把AI用顺-心法讲义"
)

# —— 必要文件清单（缺一个就报错） ——
REQUIRED_FILES=(
  "$INSTALLER_DIR/开始安装.html"
  "$INSTALLER_DIR/install.command"
  "$INSTALLER_DIR/install.ps1"
  "$INSTALLER_DIR/安装-Windows.bat"
  "$INSTALLER_DIR/更新-Windows.bat"
  "$INSTALLER_DIR/update.command"
  "$INSTALLER_DIR/update.ps1"
  "$INSTALLER_DIR/claude-md-template.md"
  "$INSTALLER_DIR/check-update.sh"
  "$INSTALLER_DIR/check-update.ps1"
  "$INSTALLER_DIR/inject-memory.sh"
  "$INSTALLER_DIR/inject-memory.ps1"
  "$INSTALLER_DIR/auto-memory.sh"
  "$INSTALLER_DIR/auto-memory.ps1"
  "$INSTALLER_DIR/skills/progress/SKILL.md"
  "$INSTALLER_DIR/快速上手-3分钟.md"
  "$INSTALLER_DIR/把AI用顺-心法讲义.md"
)

echo "=== build.sh: 打包 friend-onboarding 安装包 ==="
echo ""

# --- 1. 清理 ---
echo "[1/4] 清理 + 修复行尾..."
find . -name '.DS_Store' -type f -delete 2>/dev/null || true
find . -name '._*' -type f -delete 2>/dev/null || true
# 确保 Windows .bat 文件使用 CRLF（在 Mac 上编辑可能变成 LF）
for bat in "$INSTALLER_DIR"/*.bat; do
  if [ -f "$bat" ]; then
    python3 -c "
import sys
with open(sys.argv[1], 'rb') as f:
    c = f.read()
if b'\r\n' not in c:
    c = c.replace(b'\n', b'\r\n')
    with open(sys.argv[1], 'wb') as f:
        f.write(c)
    print(f'      修复 CRLF: {sys.argv[1]}')
" "$bat" || true
  fi
done
echo "      已清理"

# --- 2. md → html ---
echo "[2/4] 生成可读 HTML..."
for name in "${MD_TO_HTML[@]}"; do
  src="$INSTALLER_DIR/${name}.md"
  dst="$INSTALLER_DIR/${name}.html"
  if [ -f "$src" ]; then
    python3 "$MD2HTML" "$src" "$dst"
  else
    echo "      错误：$src 不存在"
    exit 1
  fi
done

# --- 3. 校验 ---
echo "[3/4] 校验必要文件..."
MISSING=()
for f in "${REQUIRED_FILES[@]}"; do
  if [ ! -f "$f" ]; then
    MISSING+=("$f")
  fi
done
if [ ${#MISSING[@]} -gt 0 ]; then
  echo "      错误：以下文件缺失，无法打包："
  for f in "${MISSING[@]}"; do
    echo "        - $f"
  done
  exit 1
fi
echo "      全部 ${#REQUIRED_FILES[@]} 个文件就位"

echo "      校验脚本语法..."
bash -n "$INSTALLER_DIR/install.command" \
  "$INSTALLER_DIR/update.command" \
  "$INSTALLER_DIR/check-update.sh" \
  "$INSTALLER_DIR/inject-memory.sh" \
  "$INSTALLER_DIR/auto-memory.sh"
python3 -m py_compile "$MD2HTML"
find build -type d -name '__pycache__' -prune -exec rm -rf {} + 2>/dev/null || true
echo "      脚本语法通过（PowerShell 仍需 Windows 真机最终验证）"

# --- 4. 打包（用 Python 保证 UTF-8 文件名） ---
echo "[4/4] 打包 $ZIP_NAME..."
rm -f "$ZIP_NAME"

python3 - "$ZIP_NAME" "$INSTALLER_DIR" <<'PY'
import zipfile, os, sys, pathlib

zip_name, src_dir = sys.argv[1], sys.argv[2]
src_path = pathlib.Path(src_dir)

count = 0
with zipfile.ZipFile(zip_name, 'w', zipfile.ZIP_DEFLATED) as zf:
    for f in sorted(src_path.rglob('*')):
        if f.is_dir():
            continue
        # 跳过垃圾文件 + 讲师笔记（小富自用，不发给朋友）
        if f.name in ('.DS_Store', '讲师笔记.md') or f.name.startswith('._'):
            continue
        # Claude Code 离线缓存很大，只有 build-offline.sh 显式打开时才打包。
        if 'claude-code-cache' in f.parts and os.environ.get('INCLUDE_CLAUDE_CACHE', '0') != '1':
            continue
        # 开始安装.html 放到 zip 根目录（朋友解压后第一眼看到）
        if f.name == '开始安装.html':
            arcname = '开始安装.html'
        else:
            arcname = str(f)
        zf.write(f, arcname)
        count += 1
        print(f"        + {arcname}")

# 验证
with zipfile.ZipFile(zip_name, 'r') as zf:
    names = zf.namelist()
    for n in names:
        # 确保中文文件名带了 UTF-8 标志位
        info = zf.getinfo(n)
        if any(ord(c) > 127 for c in n):
            if not (info.flag_bits & 0x800):
                print(f"        ⚠ 警告：{n} 未设置 UTF-8 标志")
                sys.exit(1)

print(f"")
print(f"      完成：{count} 个文件 → {zip_name}")
print(f"      大小：{os.path.getsize(zip_name):,} bytes")
PY

echo ""
echo "=== 打包完成 ==="
echo ""
echo "交付物: $ZIP_NAME"
echo "发给朋友: 解压后双击「开始安装.html」，自动识别 Mac/Windows"
if [ "$INCLUDE_CLAUDE_CACHE" = "1" ]; then
  echo "离线模式: 已包含 installer/claude-code-cache（优先包内安装 Claude Code）"
else
  echo "在线小包: 不包含 Claude Code 本体；需要离线大包请运行 bash build-offline.sh"
fi
echo ""
echo "发布步骤:"
echo "  1. 先看 PUBLISH.md（当前目录在 ~/AI monorepo 内，不要直接公开推整个 git root）"
echo "  2. 按真实 GitHub owner/repo 更新脚本里的 GITHUB_USER / repo"
echo "  3. rsync 到干净导出目录，提交并推 main（README 的下载链接走 raw/main 最新 zip）"
echo "  4. 需要正式归档时，再打 tag + 上传 $ZIP_NAME 到 Release"
echo "  5. 朋友的 Claude Code 下次启动自动感知更新"
echo ""

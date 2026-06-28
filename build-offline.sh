#!/bin/bash
# ============================================================
#  build-offline.sh — 生成内置 Claude Code 的离线大包
#  用法:
#    bash build-offline.sh
#    CLAUDE_CODE_VERSION=2.1.195 bash build-offline.sh
#
#  注意:
#    - 会从 npm registry 下载 Anthropic 官方原生包到 installer/claude-code-cache/
#    - cache 不进 git；离线大包用于私下分发给朋友，不建议推公共仓库
# ============================================================
set -euo pipefail
cd "$(dirname "$0")"

VERSION="${CLAUDE_CODE_VERSION:-$(npm view @anthropic-ai/claude-code version)}"
CACHE_DIR="installer/claude-code-cache"
OFFLINE_ZIP="claude-deepseek-offline-installer.zip"

PACKAGES=(
  "@anthropic-ai/claude-code-darwin-arm64"
  "@anthropic-ai/claude-code-darwin-x64"
  "@anthropic-ai/claude-code-win32-x64"
  "@anthropic-ai/claude-code-win32-arm64"
)

echo "=== build-offline.sh: 生成离线大包 ==="
echo "Claude Code version: $VERSION"
echo ""

rm -rf "$CACHE_DIR"
mkdir -p "$CACHE_DIR"

for pkg in "${PACKAGES[@]}"; do
  echo "[download] $pkg@$VERSION"
  npm pack "$pkg@$VERSION" --pack-destination "$CACHE_DIR" >/dev/null
done

cat > "$CACHE_DIR/MANIFEST.txt" <<EOF
Claude Code offline cache

Source: npm registry
Version: $VERSION
Packages:
$(for pkg in "${PACKAGES[@]}"; do printf '  - %s@%s\n' "$pkg" "$VERSION"; done)

License:
  Each tarball includes Anthropic's LICENSE.md:
  "© Anthropic PBC. All rights reserved. Use is subject to the Legal Agreements
  outlined here: https://code.claude.com/docs/en/legal-and-compliance."

Do not commit this cache to the public repo. It is generated locally for the
offline friend-onboarding package.
EOF

echo ""
echo "[build] 打包含内置 Claude Code 的 zip..."
INCLUDE_CLAUDE_CACHE=1 bash build.sh
cp claude-deepseek-installer.zip "$OFFLINE_ZIP"

echo ""
echo "=== 离线大包完成 ==="
ls -lh "$OFFLINE_ZIP"
echo ""
echo "给朋友发这个文件：$OFFLINE_ZIP"
echo "朋友解压后双击「开始安装.html」。Claude Code 会优先从包内安装。"

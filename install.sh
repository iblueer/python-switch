#!/usr/bin/env zsh

set -e

SCRIPT_DIR="$(cd "$(dirname "${(%):-%x}")" && pwd)"
INSTALL_DIR="$HOME/.local/bin"
ZSHRC="$HOME/.zshrc"
SNIPPET_MARKER="# python-switch 自动 PATH 配置"

printf '📦 安装 python-switch ...\n'

mkdir -p "$INSTALL_DIR"
cp "$SCRIPT_DIR/python-switch" "$INSTALL_DIR/python-switch"
chmod +x "$INSTALL_DIR/python-switch"

if [[ ":$PATH:" != *":$INSTALL_DIR:"* ]]; then
  printf '📝 PATH 中缺少 %s ，将写入 ~/.zshrc\n' "$INSTALL_DIR"
  {
    echo ''
    echo '# python-switch bin 路径'
    echo 'export PATH="$HOME/.local/bin:$PATH"'
  } >> "$ZSHRC"
else
  printf 'ℹ️  PATH 已包含 %s\n' "$INSTALL_DIR"
fi

if ! grep -q "$SNIPPET_MARKER" "$ZSHRC" 2>/dev/null; then
  printf '🧩 写入 shell 启动配置...\n'
  {
    echo ''
    echo "$SNIPPET_MARKER"
    echo 'if command -v python-switch >/dev/null 2>&1; then'
    echo '  eval "$(python-switch env --quiet)"'
    echo 'fi'
    echo '# python-switch 自动 PATH 配置 END'
  } >> "$ZSHRC"
else
  printf 'ℹ️  ~/.zshrc 已包含 python-switch 配置片段\n'
fi

printf '\n✅ 安装完成！\n'
printf '   运行: python-switch status  查看当前信息\n'
printf '   可用: python-switch brew | official | status | env\n'
printf '\n重新加载 shell 以应用 PATH: source ~/.zshrc\n'

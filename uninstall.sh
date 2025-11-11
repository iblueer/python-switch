#!/usr/bin/env zsh
# 卸载 python-switch：移除可执行文件、状态目录以及在 shell 配置中写入的 PATH 片段。

set -euo pipefail

INSTALL_DIR="$HOME/.local/bin"
BIN_PATH="$INSTALL_DIR/python-switch"
STATE_DIR="${PYTHON_SWITCH_HOME:-$HOME/.python-switch}"
PATH_MARK="# python-switch bin 路径"
AUTO_BEGIN="# python-switch 自动 PATH 配置"
AUTO_END="# python-switch 自动 PATH 配置 END"
ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"
BASHRC="$HOME/.bashrc"

remove_marked_block() {
  local file="$1" begin="$2" end="$3"
  [[ -f "$file" ]] || return 0
  local tmp
  tmp="$(mktemp)"
  awk -v begin="$begin" -v end="$end" '
    BEGIN { skip=0 }
    $0 == begin { skip=1; next }
    $0 == end   { skip=0; next }
    skip==0 { print }
  ' "$file" >"$tmp"
  if cmp -s "$file" "$tmp"; then
    rm -f "$tmp"
  else
    mv "$tmp" "$file"
    printf '⚙️  已从 %s 移除自动 PATH 片段\n' "$file"
  fi
}

remove_path_hint() {
  local file="$1" mark="$2"
  [[ -f "$file" ]] || return 0
  local tmp
  tmp="$(mktemp)"
  awk -v mark="$mark" '
    BEGIN { skip=0 }
    {
      if (skip==1) { skip=0; next }
      if ($0 == mark) { skip=1; next }
      print
    }
  ' "$file" >"$tmp"
  if cmp -s "$file" "$tmp"; then
    rm -f "$tmp"
  else
    mv "$tmp" "$file"
    printf '⚙️  已从 %s 移除 PATH 提示片段\n' "$file"
  fi
}

remove_path_hint "$ZSHRC" "$PATH_MARK"
remove_path_hint "$BASHRC" "$PATH_MARK"
remove_marked_block "$ZSHRC" "$AUTO_BEGIN" "$AUTO_END"
remove_marked_block "$BASHRC" "$AUTO_BEGIN" "$AUTO_END"

if [[ -f "$BIN_PATH" ]]; then
  rm -f "$BIN_PATH"
  printf '🧹 已删除可执行文件：%s\n' "$BIN_PATH"
else
  printf 'ℹ️  未发现可执行文件：%s\n' "$BIN_PATH"
fi

if [[ -d "$STATE_DIR" ]]; then
  rm -rf "$STATE_DIR"
  printf '🧹 已删除状态目录：%s\n' "$STATE_DIR"
else
  printf 'ℹ️  未发现状态目录：%s\n' "$STATE_DIR"
fi

printf '\npython-switch 已卸载。重新打开 shell 或执行 source ~/.zshrc 以刷新环境。\n'

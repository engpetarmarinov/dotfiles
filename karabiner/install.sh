#!/bin/bash
# karabiner — macOS only
#
# Links ~/.config/karabiner to the dotfiles config. The whole directory is
# linked (not karabiner.json) because Karabiner rewrites the file in place
# and would replace a symlinked file with a regular one.
#
# The config makes macOS treat the keyboard as ANSI (US), so on a UK/ISO
# MacBook the key below Esc types ` and ~ instead of § and ±.
set -euo pipefail

[ "$(uname -s)" = "Darwin" ] || exit 0

# Only on machines listed in karabiner/hosts (the Brewfile uses the same list).
host=$(scutil --get LocalHostName 2>/dev/null || true)
if ! grep -qx "$host" "$HOME/.dotfiles/karabiner/hosts"; then
  exit 0
fi

SRC="$HOME/.dotfiles/karabiner/config"
DST="$HOME/.config/karabiner"

mkdir -p "$HOME/.config"
if [ -L "$DST" ] && [ "$(readlink "$DST")" = "$SRC" ]; then
  exit 0
fi
if [ -e "$DST" ] || [ -L "$DST" ]; then
  echo "karabiner: backing up $DST to $DST.backup"
  rm -rf "$DST.backup"
  mv "$DST" "$DST.backup"
fi
ln -s "$SRC" "$DST"
echo "karabiner: linked $DST -> $SRC"

#!/bin/bash
# Keyboard modifier remaps for Macs WITHOUT Karabiner (see karabiner/hosts).
# These are the same settings as System Settings → Keyboard → Keyboard Shortcuts
# → Modifier Keys, stored per keyboard (vendor-product-0). On Karabiner machines
# the remaps live in karabiner/config/karabiner.json instead.
#
# Takes effect after logging out and back in, or after reconnecting the keyboard.
set -euo pipefail

[ "$(uname -s)" = "Darwin" ] || exit 0

host=$(scutil --get LocalHostName 2>/dev/null || true)
if grep -qx "$host" "$HOME/.dotfiles/karabiner/hosts" 2>/dev/null; then
  exit 0
fi

# HID usages (page << 32 | usage)
CAPS_LOCK=30064771129      # 0x700000039
ESCAPE=30064771113         # 0x700000029
LEFT_CTRL=30064771296      # 0x7000000E0
RIGHT_CTRL=30064771300     # 0x7000000E4
LEFT_CMD=30064771299       # 0x7000000E3
RIGHT_CMD=30064771303      # 0x7000000E7
FN=1095216660483           # 0xFF00000003 (Apple vendor keyboard fn)
GLOBE=280379760050179      # 0xFF0100000003 (Apple top case fn/globe key)

map() {
  echo "<dict><key>HIDKeyboardModifierMappingSrc</key><integer>$1</integer><key>HIDKeyboardModifierMappingDst</key><integer>$2</integer></dict>"
}

# Built-in keyboard (Apple Silicon reports vendor/product 0-0):
# Caps Lock → Esc, Globe/fn ↔ left Cmd, right Cmd ↔ fn
defaults -currentHost write -g com.apple.keyboard.modifiermapping.0-0-0 -array \
  "$(map $CAPS_LOCK $ESCAPE)" \
  "$(map $GLOBE $LEFT_CMD)" \
  "$(map $LEFT_CMD $FN)" \
  "$(map $RIGHT_CMD $FN)" \
  "$(map $FN $RIGHT_CMD)"

# Dygma Raise 2 (vendor 13807, product 33), PC layout:
# Caps Lock → Esc, Ctrl → Cmd, Win → Ctrl
defaults -currentHost write -g com.apple.keyboard.modifiermapping.13807-33-0 -array \
  "$(map $CAPS_LOCK $ESCAPE)" \
  "$(map $LEFT_CTRL $LEFT_CMD)" \
  "$(map $LEFT_CMD $LEFT_CTRL)" \
  "$(map $RIGHT_CTRL $RIGHT_CMD)" \
  "$(map $RIGHT_CMD $RIGHT_CTRL)"

echo "keyboard-modifiers: remaps saved (log out and back in to apply)"

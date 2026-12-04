#!/bin/bash
# rectangle — macOS only
#
# Rectangle imports ~/Library/Application Support/Rectangle/RectangleConfig.json
# at launch (and renames it afterwards), so copy the config there and (re)start
# the app. The config enables launch-on-login.
set -euo pipefail

[ "$(uname -s)" = "Darwin" ] || exit 0
[ -d /Applications/Rectangle.app ] || { echo "rectangle: app not installed, skipping"; exit 0; }

DIR="$HOME/Library/Application Support/Rectangle"
mkdir -p "$DIR"
cp "$HOME/.dotfiles/rectangle/RectangleConfig.json" "$DIR/RectangleConfig.json"

osascript -e 'quit app "Rectangle"' 2>/dev/null || true
sleep 1
open -a Rectangle
echo "rectangle: config imported, app started"

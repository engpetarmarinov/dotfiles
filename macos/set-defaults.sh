# Always open everything in Finder's list view. This is important.
defaults write com.apple.Finder FXPreferredViewStyle Nlsv

# Set the Finder prefs for showing a few different volumes on the Desktop.
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true

# Move Dock to the left
defaults write com.apple.dock orientation -string "right"

# Enable auto-hide
defaults write com.apple.dock autohide -bool true

# Automatically hide the menu bar in macOS for all apps
defaults write NSGlobalDomain _HIHideMenuBar -bool true

# Disable natural scrolling
defaults write -g com.apple.swipescrolldirection -bool false

# Scroll wheel scaling. Keep this at the macOS default; a stray 0.125 was found
# on this machine and it aggravates the macOS 26 discrete-wheel bug (see
# linearmouse/install.sh). -1 does NOT disable scroll acceleration.
defaults write -g com.apple.scrollwheel.scaling -float 0.4

# Fast animations
defaults write com.apple.dock mineffect -string scale
defaults write com.apple.dock autohide-time-modifier -float 0
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock showhidden -bool true

# Option+Q switches keyboard layout ("Select the previous input source", id 60).
# parameters = (char code of 'q', virtual key code of Q, Option modifier mask)
# XML value, not '{ enabled = 1; ... }': that old-style syntax stores everything
# as strings, and macOS ignores the shortcut.
defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add 60 \
  '<dict><key>enabled</key><true/><key>value</key><dict><key>parameters</key><array><integer>113</integer><integer>12</integer><integer>524288</integer></array><key>type</key><string>standard</string></dict></dict>'
# Takes effect after logging out and back in (activateSettings reloads some
# settings, but not this shortcut).
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u

# Modifier key remaps (Caps Lock → Esc, etc.) on Macs without Karabiner
bash "$(dirname "$0")/keyboard-modifiers.sh" || echo "⚠ could not set keyboard modifier remaps"

# Keyboard backlight off, and don't turn it back on in low light.
# No defaults key exists for this, so it calls the private CoreBrightness API.
swift "$(dirname "$0")/keyboard-backlight.swift" || echo "⚠ could not turn off keyboard backlight"

# Apply changes
killall Dock
killall Finder
killall SystemUIServer

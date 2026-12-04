#!/bin/bash
set -euo pipefail

ZSH="$HOME/.oh-my-zsh"
ZSH_CUSTOM="$ZSH/custom"

fail() { echo "✗ zsh/install.sh: $*" >&2; exit 1; }

clone() {
  local url=$1 dest=$2
  echo "› cloning $url"
  git clone --depth=1 "$url" "$dest" </dev/null || fail "git clone failed: $url"
}

# Download the oh-my-zsh installer first, so a curl failure aborts the script
# instead of running `sh -c ""` (which succeeds and does nothing).
installer=$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh) \
  || fail "could not download the oh-my-zsh installer"

# Install oh-my-zsh
rm -rf "$ZSH"
# --unattended: don't `exec zsh` at the end or run chsh. Otherwise the installer
# replaces itself with a login shell, and the steps below never run.
# </dev/null: don't read from the caller's stdin (script/install pipes the
# installer list through it).
ZSH="$ZSH" KEEP_ZSHRC=yes sh -c "$installer" "" --unattended </dev/null \
  || fail "oh-my-zsh installer failed"

clone https://github.com/romkatv/powerlevel10k.git            "$ZSH_CUSTOM/themes/powerlevel10k"
clone https://github.com/zsh-users/zsh-autosuggestions        "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
clone https://github.com/zsh-users/zsh-syntax-highlighting    "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"

# Check that everything zsh/config.zsh needs is there.
for f in \
  "$ZSH/oh-my-zsh.sh" \
  "$ZSH_CUSTOM/themes/powerlevel10k/powerlevel10k.zsh-theme" \
  "$ZSH_CUSTOM/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" \
  "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
do
  [ -f "$f" ] || fail "missing after install: $f"
done

echo "✓ oh-my-zsh, powerlevel10k and plugins installed"

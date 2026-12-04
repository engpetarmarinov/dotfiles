#!/bin/sh
#
# Homebrew
#
# This installs some of the common dependencies needed (or at least desired)
# using Homebrew. macOS only.

# Skip on non-macOS systems
if [ "$(uname -s)" != "Darwin" ]; then
  exit 0
fi

# Check for Homebrew
if test ! $(which brew)
then
  echo "  Installing Homebrew for you."

  installer=$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh) \
    || { echo "✗ could not download the Homebrew installer" >&2; exit 1; }
  /bin/bash -c "$installer" || { echo "✗ Homebrew installer failed" >&2; exit 1; }
fi

exit 0

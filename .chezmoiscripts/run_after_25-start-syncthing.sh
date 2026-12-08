#!/usr/bin/env bash
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
    exit 0
fi

if launchctl print "gui/$(id -u)/sh.brew.syncthing" >/dev/null 2>&1; then
    exit 0
fi

PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
export PATH
brew services start syncthing

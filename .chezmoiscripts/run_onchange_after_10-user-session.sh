#!/usr/bin/env bash
set -euo pipefail

if command -v xdg-user-dirs-update >/dev/null; then
    xdg-user-dirs-update
fi
printf '\n%s\n' 'Start the i3 desktop from a login TTY with startx.'

xdg-mime default yazi-terminal.desktop inode/directory

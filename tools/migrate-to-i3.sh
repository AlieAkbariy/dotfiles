#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mode=${1:-install}
case $mode in
    --stage|install) ;;
    *) printf '%s\n' 'Usage: migrate-to-i3.sh [--stage]' >&2; exit 2 ;;
esac
if (( EUID == 0 )); then
    printf '%s\n' 'Run as the desktop user. The package installer invokes sudo.' >&2
    exit 1
fi

# Stage only new targets so the running desktop keeps its shared files.
new_targets=(
    .xinitrc .config/i3 .config/i3status .config/rofi .config/dunst
    .config/picom .config/alacritty .config/xsettingsd
    .config/xdg-desktop-portal/i3-portals.conf Pictures/wallpapers/codex-graphite-aurora.png
)
targets=("${new_targets[@]/#/$HOME/}")
if [[ $mode == --stage ]]; then
    chezmoi --source "$repo" apply --exclude=scripts "${targets[@]}"
    exit 0
fi

"$repo/tools/install-arch-packages.sh"
targets+=(
    "$HOME/.local/bin/terminal" "$HOME/.local/bin/start-ssh-agent.sh"
    "$HOME/.config/gtk-3.0/settings.ini" "$HOME/.config/gtk-4.0/settings.ini"
    "$HOME/.config/qt6ct/qt6ct.conf" "$HOME/.config/fish/config.fish"
)
chezmoi --source "$repo" apply --exclude=scripts "${targets[@]}"

# Remove the retired launch overrides while retaining custom shell aliases.
aliases="$HOME/.config/fish/conf.d/alias.fish"
if [[ -f $aliases ]]; then
    sed -i '/^alias code="code --ozone-platform=wayland"$/d; /^alias sway=.*\/\.config\/sway\/scripts\/start\.sh"$/d' "$aliases"
fi

for service in mako.service hyprpolkitagent.service; do
    if systemctl --user is-enabled --quiet "$service"; then
        systemctl --user disable --now "$service"
    fi
done
xdg-user-dirs-update
printf '\n%s\n' 'Start the i3 desktop from this login TTY with startx.'

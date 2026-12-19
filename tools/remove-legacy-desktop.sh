#!/usr/bin/env bash
set -euo pipefail

mode=${1:---dry-run}
case $mode in
    --dry-run|--apply) ;;
    *) printf '%s\n' 'Usage: remove-legacy-desktop.sh [--dry-run|--apply]' >&2; exit 2 ;;
esac
if (( EUID == 0 )); then
    printf '%s\n' 'Run as the user who owns the desktop. The package transaction uses sudo.' >&2
    exit 1
fi

candidates=(
    hyprland hyprland-guiutils hyprland-qt-support hypridle hyprlock hyprpaper
    hyprlauncher hyprpolkitagent hyprcursor hyprgraphics hyprlang hyprtoolkit
    hyprutils hyprwayland-scanner hyprwire xdg-desktop-portal-hyprland
    waybar wofi foot mako cliphist wl-clipboard grim slurp swappy swww awww swayimg nwg-look
    kwin plasma-workspace plasma-integration xdg-desktop-portal-kde
)
installed="$(pacman -Qq)"
packages=()
for package in "${candidates[@]}"; do
    if grep -Fxq -- "$package" <<< "$installed"; then
        packages+=("$package")
    fi
done

config_paths=(
    .config/hypr .config/waybar .config/wofi .config/foot .config/mako
    .config/xdg-desktop-portal/hyprland-portals.conf
    .local/share/applications/foot.desktop .local/share/applications/footclient.desktop
    .local/share/applications/foot-server.desktop
)
backup_root="${XDG_STATE_HOME:-$HOME/.local/state}/i3-migration"
if [[ $mode == --dry-run ]]; then
    if (( ${#packages[@]} )); then
        printf '%s\n' 'Packages in the removal transaction:'
        pacman -Rs --print --print-format '%n %v' "${packages[@]}"
    fi
    printf '\nLegacy files to move under %s:\n' "$backup_root"
    for path in "${config_paths[@]}"; do
        if [[ -e "$HOME/$path" || -L "$HOME/$path" ]]; then
            printf '  %s\n' "$path"
        fi
    done
    exit 0
fi

if [[ ${XDG_SESSION_TYPE:-} != x11 ]] || ! i3-msg -t get_version >/dev/null 2>&1 ||
    pgrep -u "$UID" -x 'Hyprland|kwin_wayland|kwin_x11|startplasma-wayland' >/dev/null; then
    printf '%s\n' 'Log out of the old session, start i3 on X11, then run this from its terminal.' >&2
    exit 1
fi
pacman -Q i3-wm xorg-server xorg-xinit alacritty rofi dunst xdg-desktop-portal-gtk playerctl >/dev/null

if (( ${#packages[@]} )); then
    sudo pacman -Rs "${packages[@]}"
fi

backup=''
for path in "${config_paths[@]}"; do
    if [[ -e "$HOME/$path" || -L "$HOME/$path" ]]; then
        if [[ -z $backup ]]; then
            mkdir -p -- "$backup_root"
            backup="$(mktemp -d "$backup_root/legacy.XXXXXXXX")"
            printf 'Moving legacy desktop files to %s\n' "$backup"
        fi
        mkdir -p -- "$backup/${path%/*}"
        mv -- "$HOME/$path" "$backup/$path"
    fi
done
systemctl --user daemon-reload

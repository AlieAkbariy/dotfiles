#!/usr/bin/env bash
set -euo pipefail

desktop_packages=(
  xorg-server xorg-xinit xf86-input-libinput xorg-xrandr xorg-setxkbmap
  xorg-xinput xorg-xset numlockx
  i3-wm i3status i3lock xss-lock picom rofi dunst libnotify feh
  flameshot copyq alacritty fish
  xsettingsd polkit-gnome xdg-desktop-portal-gtk xdg-utils xdg-user-dirs
  gsettings-desktop-schemas adw-gtk-theme papirus-icon-theme qt6ct
  noto-fonts noto-fonts-emoji ttf-jetbrains-mono ttf-jetbrains-mono-nerd
  networkmanager network-manager-applet bluez bluez-utils blueman
  pipewire pipewire-pulse wireplumber playerctl pavucontrol brightnessctl
  dolphin kio-fuse breeze firefox openssh
)

developer_packages=(
  base-devel eza bat zoxide ripgrep fd fzf btop fastfetch lazygit dust duf fnm
  dbeaver docker docker-compose docker-buildx pacman-contrib reflector
  rsync sshfs pass proxychains-ng curl wget python unzip zip man-db man-pages less
)

mode=${1:-desktop}
case $mode in
  --list) printf '%s\n' "${desktop_packages[@]}" "${developer_packages[@]}"; exit 0 ;;
  desktop) packages=("${desktop_packages[@]}") ;;
  --dev) packages=("${desktop_packages[@]}" "${developer_packages[@]}") ;;
  *) printf '%s\n' 'Usage: install-arch-packages.sh [--dev|--list]' >&2; exit 2 ;;
esac

if [[ ! -f /etc/arch-release ]]; then
  printf '%s\n' 'Skipping Arch Linux package installation on this distribution.'
  exit 0
fi

elevate=()
if (( EUID != 0 )); then
  elevate=(sudo)
fi

if ! pacman -Q "${packages[@]}" >/dev/null 2>&1; then
  "${elevate[@]}" pacman -Syu --needed "${packages[@]}"
fi

# Retain shared dependencies that the new desktop uses when pruning the old one.
installed_as_deps="$(pacman -Qdq)"
explicit=()
for package in "${packages[@]}"; do
  if grep -Fxq -- "$package" <<< "$installed_as_deps"; then
    explicit+=("$package")
  fi
done
if (( ${#explicit[@]} )); then
  "${elevate[@]}" pacman -D --asexplicit "${explicit[@]}"
fi

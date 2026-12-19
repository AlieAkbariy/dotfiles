#!/usr/bin/env bash
set -euo pipefail

repo_packages=(yazi dbeaver telegram-desktop)
aur_packages=(visual-studio-code-bin mongodb-compass postman-bin)

if [[ ${1:-} == --list-aur ]]; then
    printf '%s\n' "${aur_packages[@]}"
    exit 0
fi
[[ -f /etc/arch-release ]] || exit 0

install_apps() (
    if ! command -v paru >/dev/null; then
        sudo pacman -Syu --needed base-devel git
        build_dir="$(mktemp -d "${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/paru-build.XXXXXXXX")"
        git clone --depth 1 https://aur.archlinux.org/paru-bin.git "$build_dir/paru-bin"
        cd "$build_dir/paru-bin"
        makepkg -si --needed
    fi
    local packages=("${repo_packages[@]}" "${aur_packages[@]}")
    if ! pacman -Q "${packages[@]}" >/dev/null 2>&1; then
        paru -Syu --needed "${packages[@]}"
    fi
)

install_chatgpt() (
    if grep -Fxq chatgpt-bin <<< "$(pacman -Qq)"; then
        exit 0
    fi
    local installer
    installer="$(mktemp)"
    trap 'unlink -- "$installer"' EXIT
    curl --proto '=https' --tlsv1.2 -fLSs --retry 2 -o "$installer" \
        https://persistent.oaistatic.com/codex-app-prod/linux/install-arch.sh
    sudo bash "$installer"
)

install_apps
install_chatgpt

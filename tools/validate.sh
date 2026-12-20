#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
scratch="$(mktemp -d)"
trap 'rm -rf -- "$scratch"' EXIT
mkdir -p "$scratch/home"
touch "$scratch/config.toml"
chezmoi_cmd=(chezmoi --config "$scratch/config.toml" --source "$repo"
    --destination "$scratch/home" --persistent-state "$scratch/state.boltdb")

printf '%s\n' 'Rendering chezmoi into a temporary home'
"${chezmoi_cmd[@]}" apply --exclude=scripts

printf '%s\n' 'Checking shell syntax'
sh -n "$scratch/home/.xinitrc"
for file in "$scratch/home/.config/i3/scripts/"* "$scratch/home/.local/bin/"* "$repo/tools/"*.sh; do
    if [[ $(head -n1 "$file") == '#!/usr/bin/env python3' ]]; then
        if command -v python3 >/dev/null; then
            python3 -c 'import ast, pathlib, sys; ast.parse(pathlib.Path(sys.argv[1]).read_text())' "$file"
        fi
    else
        bash -n "$file"
    fi
done
for file in "$repo/.chezmoiscripts/"*.sh*; do
    if [[ $file == *.tmpl ]]; then
        "${chezmoi_cmd[@]}" execute-template < "$file" | bash -n
    else
        bash -n "$file"
    fi
done
if command -v fish >/dev/null; then
    while IFS= read -r -d '' file; do
        fish --no-config -n "$file"
    done < <(find "$scratch/home/.config/fish" -type f -name '*.fish' -print0)
fi

if command -v i3 >/dev/null; then
    printf '%s\n' 'Checking the rendered i3 config'
    i3 -C -c "$scratch/home/.config/i3/config"
else
    printf '%s\n' 'Skipping i3 parser check because i3 is unavailable'
fi
if command -v pacman >/dev/null; then
    printf '%s\n' 'Checking Arch package names'
    mapfile -t packages < <("$repo/tools/install-arch-packages.sh" --list)
    pacman -Si "${packages[@]}" >/dev/null
fi

printf '%s\n' 'Checking for machine-specific values'
if (cd "$repo" && rg -q --glob '!tools/validate.sh' 'sshpass[[:space:]]+-p|49aZ|b7px|TgM7|dFHY|/home/ali|91\.107|65\.109' .); then
    printf '%s\n' 'Found a machine-specific value in the dotfiles.' >&2
    exit 1
fi
printf '%s\n' 'OK'

#!/usr/bin/env bash
set -euo pipefail

# Persist the startup preference without interrupting this session's containers.
command -v systemctl >/dev/null || exit 0
units=()
for unit in docker.service docker.socket; do
    if [[ $(systemctl is-enabled "$unit" 2>/dev/null || true) == enabled ]]; then
        units+=("$unit")
    fi
done
if (( ${#units[@]} )); then
    sudo systemctl disable "${units[@]}"
fi

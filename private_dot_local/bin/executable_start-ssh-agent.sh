#!/usr/bin/env bash
set -euo pipefail

if [[ -n ${SSH_AUTH_SOCK:-} && -S $SSH_AUTH_SOCK ]]; then
    exit 0
fi

: "${XDG_RUNTIME_DIR:?An active login session is required to start the SSH agent}"
socket="$XDG_RUNTIME_DIR/ssh-agent.socket"
systemctl --user start ssh-agent.socket
if [[ ! -S $socket ]]; then
    printf '%s\n' 'The OpenSSH agent socket is unavailable.' >&2
    exit 1
fi
systemctl --user set-environment "SSH_AUTH_SOCK=$socket"

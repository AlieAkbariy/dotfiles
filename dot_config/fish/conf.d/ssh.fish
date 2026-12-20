status is-interactive; or return

# Keep a working inherited socket, including agents forwarded over SSH.
if not test -S "$SSH_AUTH_SOCK"; and set -q XDG_RUNTIME_DIR[1]
    set -l socket "$XDG_RUNTIME_DIR/ssh-agent.socket"
    if test -S "$socket"
        set -gx SSH_AUTH_SOCK "$socket"
    end
end

function __dotfiles_start_ssh_agent
    if test -S "$SSH_AUTH_SOCK"
        return 0
    end

    "$HOME/.local/bin/start-ssh-agent.sh"; or return 1
    set -gx SSH_AUTH_SOCK "$XDG_RUNTIME_DIR/ssh-agent.socket"
end

function ssha --description 'Load an SSH key into the agent'
    __dotfiles_start_ssh_agent; or return 1

    if test (count $argv) -gt 0
        command ssh-add $argv
        return $status
    end

    set -l key "$HOME/.ssh/id_ed25519"
    if test -r "$key.pub"; and command ssh-add -T "$key.pub" >/dev/null 2>&1
        return 0
    end
    command ssh-add "$key"
end

function sshd --description 'Unload an SSH key from the agent'
    if not test -S "$SSH_AUTH_SOCK"
        printf '%s\n' 'No SSH agent is available. Run ssha to load a key.' >&2
        return 1
    end

    if test (count $argv) -gt 0
        command ssh-add -d $argv
    else
        command ssh-add -d "$HOME/.ssh/id_ed25519.pub"
    end
end

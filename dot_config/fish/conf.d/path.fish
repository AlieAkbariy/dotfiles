if not set -q BUN_INSTALL[1]
    set -gx BUN_INSTALL "$HOME/.bun"
end

fish_add_path --path "$HOME/.local/bin" "$BUN_INSTALL/bin" /usr/local/go/bin /opt/flutter/bin

if status is-interactive; and type -q go
    set -l go_env (command go env GOBIN GOPATH 2>/dev/null)
    set -l go_bin "$go_env[1]"
    if test -z "$go_bin"; and test -n "$go_env[2]"
        set -l go_roots (string split : -- "$go_env[2]")
        set go_bin "$go_roots[1]/bin"
    end
    if test -n "$go_bin"; and not contains -- "$go_bin" $PATH
        set -gx PATH $PATH "$go_bin"
    end
end

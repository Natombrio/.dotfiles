# Shell configuration
set fish_greeting

# Aliases
alias ls exa
alias l "exa -la"
alias ll "exa -l"
alias gs "git status"
alias glo "git log"
alias ga "git add"
alias gcom "git commit"
alias greb "git rebase"
alias gP "git push"
alias gp "git pull"
alias y "yazi"

function create_herdr_ws
    set -l workspace_name $argv[1]
    set -l ws_id (herdr workspace create --label $workspace_name --cwd (pwd) | jq -r '.result.workspace.workspace_id')
    herdr tab rename $ws_id:t1 agent
    herdr tab create --workspace $ws_id --label shell
    herdr tab create --workspace $ws_id --label server
    herdr tab create --workspace $ws_id --label todo
end


alias cat bat
abbr -a v nvim


# Environment configuration
set -x EDITOR nvim
set -x FZF_DEFAULT_COMMAND fd --hidden --follow --exclude .git
set -x LOCALE_ARCHIVE /usr/lib/locale/locale-archive
set -x LLAMA_SERVER_URL http://127.0.0.1:8877
set -x REX_APP /home/pakke/Tools/rex-rune/target/release/rex-rune
if type -q device_specific
    device_specific
end

if set -q XDG_RUNTIME_DIR; and not set -q SSH_AUTH_SOCK
    set -gx SSH_AUTH_SOCK "$XDG_RUNTIME_DIR/ssh-agent.socket"
end

if status is-interactive
    set -gx ATUIN_NOBIND "true"
    atuin init fish | source
    bind \cr _atuin_search
end

# Paths
fish_add_path ~/.local/bin/

## Starship
if type -q starship
    mkdir -p ~/.cache/starship/
    starship init fish | source
end

## Zoxide
if type -q zoxide
    zoxide init fish | source
end

## cargo
if type -q cargo
    fish_add_path ~/.cargo/bin
end
## Sccache
if type -q sccache
    set -gx RUSTC_WRAPPER (command -s sccache)
    set -gx SCCACHE_DIR ~/.cache/sccache
    set -gx SCCACHE_CACHE_SIZE 30G
end

# bun
if type -q bun
    set -x BUN_INSTALL "$HOME/.bun"
    set -x PATH $BUN_INSTALL/bin $PATH
end

if type -q npm
    set -gx npm_config_prefix "$HOME/.local"
    fish_add_path $HOME/.local/bin
end

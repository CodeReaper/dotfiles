# cspell:disable

# reset alacritty
if [[ ${ALACRITTY_START_AT_HOME:-} == 1 ]]; then
  unset ALACRITTY_START_AT_HOME
  builtin cd -- "$HOME"
fi

# env
if test -f /opt/homebrew/bin/brew; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

if test -d ~/.local/bin/; then
    export PATH="$PATH:$(realpath ~/.local/bin/)"
fi

if command -v asdf 2>&1 >/dev/null && test -d ~/.asdf/shims/; then
    export PATH="$PATH:$(realpath ~/.asdf/shims/)"
fi

if test -f ~/.dotnet/dotnet; then
    export PATH="$PATH:$(realpath ~/.dotnet/):$(realpath ~/.dotnet/)/tools"
    export DOTNET_ROOT=$(realpath ~/.dotnet/)
fi

export HOMEBREW_NO_INSTALL_CLEANUP=1
export LDFLAGS="-L/usr/local/opt/icu4c/lib -L/usr/local/opt/sqlite/lib -L/opt/homebrew/opt/openssl/lib"
export CPPFLAGS="-I/usr/local/opt/icu4c/include -I/usr/local/opt/sqlite/include -I/opt/homebrew/opt/openssl/include"
export EDITOR="code --wait"
export TZ='Europe/Copenhagen'

if command -v colima &>/dev/null; then
    export DOCKER_HOST="unix://${HOME}/.colima/default/docker.sock"
    export TESTCONTAINERS_DOCKER_SOCKET_OVERRIDE=/var/run/docker.sock
fi

if test -f ~/.env; then
    ZONE=$(grep -E '^ZONE ?= ?(WORK|PERSONAL)$' ~/.env | tr -d ' ' | cut -d= -f2)
    if test -n "$ZONE"; then
        export OPENCODE_CONFIG="$HOME/.config/opencode/profiles/${${ZONE}:l}/opencode.jsonc"
    fi
fi

# load aliases
source ~/.aliases

# enable git autocomplete - man zshcompsys
autoload -Uz compinit
compinit -D
_g() {
    local service=git

    if [[ "$PWD" = "$HOME" ]]; then
        local -x GIT_DIR="$HOME/.stowed"
        local -x GIT_WORK_TREE="$HOME"
    fi

    _git "$@"
}
compdef _g g

# configure shell prompt
preexec() {
    COMMAND_EXECUTED=1
}
precmd() {
    CUSTOM="$?: "
    if [[ ! $COMMAND_EXECUTED -eq 1 ]]; then
        CUSTOM="0: "
    fi
    unset COMMAND_EXECUTED

    g rev-parse --is-inside-work-tree 2>/dev/null 1>/dev/null || return

    local branch
    branch=$(g symbolic-ref --short HEAD 2>/dev/null || g rev-parse --short HEAD 2>/dev/null)

    local git_status
    git_status=$(g status --porcelain=2)

    local buffer="" indicators=""
    if echo "$git_status" | grep -Eq '^\?'; then
        indicators+="?"
    fi
    if echo "$git_status" | grep -Eq '^[1,2] .[AM]'; then
        indicators+="✗"
    elif echo "$git_status" | grep -Eq '^[1,2] [AM]'; then
        indicators+="✓"
    fi
    [[ -n "$indicators" ]] && buffer=" "

    CUSTOM="(${branch}${buffer}${indicators}) ${CUSTOM}"
}
setopt PROMPT_SUBST
PROMPT='$(date +%H:%M) ${PWD/#$HOME/~} $CUSTOM'

# load keys for ssh agent
if [ ! -S "$SSH_AUTH_SOCK" ] || ! kill -0 "$SSH_AGENT_PID" 2>/dev/null || ! pgrep -x ssh-agent >/dev/null 2>&1; then
    test -f ~/.ssh/.env && source ~/.ssh/.env >/dev/null

    if [ ! -S "$SSH_AUTH_SOCK" ] || ! kill -0 "$SSH_AGENT_PID" 2>/dev/null || ! pgrep -x ssh-agent >/dev/null 2>&1; then
        echo "Starting ssh-agent..."
        ssh-agent -s >~/.ssh/.env
        chmod 600 ~/.ssh/.env
        source ~/.ssh/.env
        ssh-add ~/.ssh/id_ed25519 ~/.ssh/id_rsa ~/.ssh/work_rsa 2>/dev/null
    fi
fi

# configure terminal

unsetopt BEEP
ulimit -Sn 8192

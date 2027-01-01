# --- XDG Directories ---
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

# --- Environment Variables ---
export CARGO_HOME="$XDG_DATA_HOME/cargo"
export RUSTUP_HOME="$XDG_DATA_HOME/rustup"
export GOROOT="/usr/local/go"
export GOPATH="$XDG_DATA_HOME/go"
export PATH="$PATH:$HOME/bin:/usr/local/bin:$GOPATH/bin:$GOROOT/bin:$HOME/.local/bin:$CARGO_HOME/bin:$XDG_DATA_HOME/npm/bin/:$XDG_CONFIG_HOME/emacs/bin"
export GTK2_RC_FILES="$XDG_CONFIG_HOME/gtk-2.0/gtkrc"
export LESSHISTFILE="$XDG_STATE_HOME/less/history"
export MYSQL_HISTFILE="$XDG_DATA_HOME/mysql_history"
export NPM_CONFIG_USERCONFIG="$XDG_CONFIG_HOME/npm/npmrc"
export _JAVA_OPTIONS="-Djava.util.prefs.userRoot=$XDG_CONFIG_HOME/java"
export DOTNET_CLI_TELEMETRY_OPTOUT=1
export AZURE_CONFIG_DIR="$XDG_DATA_HOME/azure"
export DOCKER_CONFIG="$XDG_CONFIG_HOME/docker"
export DOTNET_CLI_HOME="$XDG_DATA_HOME/dotnet"
export GIT_CONFIG_GLOBAL="$XDG_CONFIG_HOME/git/config"
export XCOMPOSEFILE="$XDG_CONFIG_HOME/x11/xcompose"

if [[ -n $SSH_CONNECTION ]]; then
	export EDITOR='vim'
else
	export EDITOR='nvim'
fi
export VISUAL='nvim'
command -v bat >/dev/null 2>&1 && export MANPAGER="bat -l man -p"
export GPG_TTY=$(tty)

# --- History ---
HISTSIZE=100000
HISTFILE="$XDG_STATE_HOME/bash/history"
HISTFILESIZE=100000
mkdir -p "$XDG_STATE_HOME/bash"
shopt -s histappend
shopt -s histreedit
shopt -s histverify
export HISTCONTROL=erasedups:ignorespace

# --- Shell behaviour ---
shopt -s autocd
if [[ $- == *i* ]]; then
	bind 'set bell-style none'
	bind 'set completion-ignore-case on'
	bind '"\e[A": history-substring-search-backward'
	bind '"\e[B": history-substring-search-forward'
	bind '"\e[1;5C": forward-word'
	bind '"\e[1;5D": backward-word'
fi

# --- Aliases ---
source "$XDG_CONFIG_HOME/shell_aliases"

# --- Zoxide ---
eval "$(zoxide init bash)"

# --- FZF Tab completion ---
if command -v fzf &>/dev/null; then
	eval "$(fzf --bash)"
fi
export FZF_DEFAULT_COMMAND='fd --type f --hidden --strip-cwd-prefix'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_DEFAULT_OPTS='
    --height=60%
    --layout=reverse
    --border=rounded
    --prompt="  "
    --pointer="  "
    --preview-window=right:65%:wrap:border-left
'
export _FZF_PREVIEW_CMD='bat --color=always --style=plain,numbers --line-range=:500 {}'
export FZF_CTRL_T_OPTS="--preview '$_FZF_PREVIEW_CMD'"

# Ctrl+F: file picker excluding hidden files
_fzf_file_no_hidden() {
	local result
	result=$(eval "${FZF_DEFAULT_COMMAND/--hidden /}" | fzf --preview "$_FZF_PREVIEW_CMD") || return
	READLINE_LINE="${READLINE_LINE:0:READLINE_POINT}$result${READLINE_LINE:READLINE_POINT}"
	((READLINE_POINT += ${#result}))
}
[[ $- == *i* ]] && bind -x '"\C-f": _fzf_file_no_hidden'

# --- yazi wrapper ---
ya() {
	local tmp
	tmp="$(mktemp -t 'yazi-cwd.XXXXX')"
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}

# --- Docker completions ---
if command -v docker &>/dev/null && docker info &>/dev/null; then
	completion_output=$(docker completion bash 2>/dev/null)
	[[ -n "$completion_output" ]] && source <(echo "$completion_output")
fi
if command -v docker-compose &>/dev/null && docker-compose info &>/dev/null; then
	completion_output=$(docker-compose completion bash 2>/dev/null)
	[[ -n "$completion_output" ]] && source <(echo "$completion_output")
fi

# --- ble.sh ---
[[ $- == *i* && -f "$XDG_DATA_HOME/blesh/ble.sh" ]] && source -- "$XDG_DATA_HOME/blesh/ble.sh" --attach=none

# --- Host-local overrides (untracked) ---
[[ -f "$XDG_CONFIG_HOME/bash/local.bash" ]] && source "$XDG_CONFIG_HOME/bash/local.bash"

# --- Oh My Posh theme ---
eval "$(oh-my-posh init bash --config ~/.config/oh-my-posh/theme.json)"
eval "$("$HOME/.local/bin/mise" activate bash)"
. "$CARGO_HOME/env"

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

[[ ! ${BLE_VERSION-} ]] || ble-attach

# =========================================================
# Neovim terminal
# =========================================================

if [[ -n "$NVIM" ]]; then
	_nvim_encode() {
		setopt localoptions extendedglob nomultibyte
		local MATCH MBEGIN MEND
		REPLY="${1//(#m)[^A-Za-z0-9\/._~-]/%${(l:2::0:)$(([##16]#MATCH))}}"
	}

	_nvim_precmd() {
		local code=$? REPLY
		[[ -n "$_nvim_running" ]] && printf '\e]133;D;%d\a' "$code"
		_nvim_running=""
		_nvim_encode "$PWD"
		printf '\e]7;file://%s%s\a' "$HOST" "$REPLY"
	}

	_nvim_preexec() {
		local REPLY
		_nvim_running=1
		_nvim_encode "${1[1,200]}"
		printf '\e]133;C;cmdline_url=%s\a' "$REPLY"
	}

	autoload -Uz add-zsh-hook
	add-zsh-hook precmd _nvim_precmd
	add-zsh-hook preexec _nvim_preexec
fi

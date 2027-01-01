#!/usr/bin/env bash
# ===============================================
# Tools used by the zsh, bash and fish configs
# ===============================================
set -euo pipefail
IFS=$'\n\t'

# Load shared library
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
source "${DOTFILES_DIR}/install/lib.sh"

LOG_FILE="${LOG_DIR}/shell-tools.log"
init_log "$LOG_FILE"

ensure_gum

banner "Shell Tools"

info_message "Installing editors and base tools via DNF..."
sudo dnf install -y curl diffutils emacs fzf git neovim vim-enhanced wget || \
	warn_message "Failed to install some DNF packages."

if has_cmd mise; then
	info_message "mise is already installed. Skipping."
else
	info_message "Installing mise to ${HOME}/.local/bin..."
	curl -fsSL https://mise.run | sh || warn_message "Failed to install mise."
fi

export PATH="${HOME}/.opencode/bin:$PATH"
if has_cmd opencode; then
	info_message "opencode is already installed. Skipping."
else
	info_message "Installing opencode to ${HOME}/.opencode/bin..."
	curl -fsSL https://opencode.ai/install | bash -s -- --no-modify-path || \
		warn_message "Failed to install opencode."
fi

bash "${DOTFILES_DIR}/install/terminal/oh-my-posh.sh" || \
	warn_message "Oh My Posh installer script failed. Check log for details."

# Every program the shell configs call (Docker is optional and guarded there)
SHELL_CMDS=(
	bat cargo curl diff dust dysk emacs eza fd fzf git mise nvim oh-my-posh
	opencode procs rg sd topgrade vim wget yazi zoxide
)

MISSING=()
for cmd in "${SHELL_CMDS[@]}"; do
	has_cmd "$cmd" || MISSING+=("$cmd")
done
if [[ ${#MISSING[@]} -gt 0 ]]; then
	warn_message "Used by the shell configs but not installed: $(IFS=' '; echo "${MISSING[*]}")"
else
	okay_message "Everything the shell configs use is installed."
fi

finish "Shell tools setup complete!"

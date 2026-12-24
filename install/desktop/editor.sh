#!/usr/bin/env bash
# ===============================================
# GUI Editor Installer (Optimized)
# ===============================================
set -euo pipefail
IFS=$'\n\t'

# Load shared library and initialize logging
DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
source "${DOTFILES_DIR}/install/lib.sh"

LOG_FILE="${LOG_DIR}/gui-editor.log"
init_log "$LOG_FILE"

ensure_gum

banner "GUI Editor Installation"

# --- 1. Dependency Checks ---
# Ensure essential system utilities are present
if ! has_cmd curl; then
	fail_message "Required command 'curl' not found. Aborting."
fi

INSTALL_CODE=false
INSTALL_CODIUM=false
INSTALL_ZED=false
INSTALL_NEOVIDE=false

# --- 2. Menu Selection ---
CHOICES=$(
	gum choose --no-limit \
		--header "Select editors to install" \
		"VS Code" \
		"VSCodium" \
		"Zed" \
		"Neovide"
)

while IFS= read -r CHOICE; do
	case "$CHOICE" in
	"VS Code") INSTALL_CODE=true ;;
	"VSCodium") INSTALL_CODIUM=true ;;
	"Zed") INSTALL_ZED=true ;;
	"Neovide") INSTALL_NEOVIDE=true ;;
	esac
done <<<"$CHOICES"

# --- 3. VS Code Installation ---
if [ "$INSTALL_CODE" = true ]; then
	info_message "Starting Visual Studio Code installation..."

	VSCODE_REPO_FILE="/etc/yum.repos.d/vscode.repo"

	if [ ! -f "$VSCODE_REPO_FILE" ]; then
		info_message "Adding VS Code repository (GPG key and repo file)..."

		log "Importing Microsoft GPG key..."
		if ! sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc; then
			warn_message "Failed to import Microsoft GPG key. Installation may fail."
		fi

		sudo tee "$VSCODE_REPO_FILE" >/dev/null <<-EOF
		[code]
		name=Visual Studio Code
		baseurl=https://packages.microsoft.com/yumrepos/vscode
		enabled=1
		gpgcheck=1
		gpgkey=https://packages.microsoft.com/keys/microsoft.asc
		EOF
	else
		info_message "VS Code repository already configured: $VSCODE_REPO_FILE."
	fi

	if has_cmd code; then
		info_message "VS Code already installed. Skipping package installation."
	else
		info_message "Installing VS Code package ('code')..."
		if sudo dnf install -y code; then
			okay_message "VS Code installed successfully."
		else
			fail_message "Failed to install VS Code package. Check $LOG_FILE for details."
		fi
	fi
fi
# --- 4. VSCodium Installation ---
if [ "$INSTALL_CODIUM" = true ]; then
	info_message "Starting VSCodium installation..."

	VSCODIUM_REPO_FILE="/etc/yum.repos.d/vscodium.repo"

	if [ ! -f "$VSCODIUM_REPO_FILE" ]; then
		info_message "Adding VSCodium repository..."

		sudo tee "$VSCODIUM_REPO_FILE" >/dev/null <<-EOF
		[gitlab.com_paulcarroty_vscodium_repo]
		name=gitlab.com_paulcarroty_vscodium_repo
		baseurl=https://paulcarroty.gitlab.io/vscodium-deb-rpm-repo/rpms/
		enabled=1
		gpgcheck=1
		repo_gpgcheck=0
		gpgkey=https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/raw/master/pub.gpg
		metadata_expire=1h
		EOF
	else
		info_message "VSCodium repository already configured: $VSCODIUM_REPO_FILE."
	fi

	if has_cmd codium; then
		info_message "VSCodium already installed. Skipping package installation."
	else
		info_message "Installing VSCodium package ('codium')..."
		if sudo dnf install -y codium; then
			okay_message "VSCodium installed successfully."
		else
			fail_message "Failed to install VSCodium package. Check $LOG_FILE for details."
		fi
	fi
fi

# --- 5. Zed Editor Installation ---
if [ "$INSTALL_ZED" = true ]; then
	info_message "Starting Zed Editor installation..."

	if has_cmd zed; then
		info_message "Zed Editor is already installed. Skipping installation."
	else
		info_message "Downloading and executing Zed install script..."

		if curl -sSfL https://zed.dev/install.sh | sh; then
			okay_message "Zed Editor installed successfully."
		else
			fail_message "Failed to install Zed Editor via the official script. Check $LOG_FILE for details."
		fi
	fi
fi

# --- 6. Neovide + tabnv.nvim Installation ---
if [ "$INSTALL_NEOVIDE" = true ]; then
	info_message "Starting Neovide installation..."

	has_cmd nvim || fail_message "Neovide needs Neovim. Run install/terminal/editor.sh first."

	NEOVIDE_BIN="$HOME/.local/bin/neovide"
	NEOVIDE_TAG="$(curl -fsSL https://api.github.com/repos/neovide/neovide/releases/latest 2>/dev/null | grep -m1 '"tag_name"' | cut -d '"' -f4 || true)"
	NEOVIDE_CURRENT="$("$NEOVIDE_BIN" --version 2>/dev/null | cut -d ' ' -f2 || true)"

	if [ -z "$NEOVIDE_TAG" ]; then
		fail_message "Could not determine the latest Neovide release."
	elif [ "$NEOVIDE_CURRENT" = "$NEOVIDE_TAG" ]; then
		info_message "Neovide $NEOVIDE_TAG is already installed. Skipping download."
	else
		NEOVIDE_TMP_DIR="$(mktemp -d)"
		if curl -fsSL -o "$NEOVIDE_TMP_DIR/neovide.tar.gz" \
			"https://github.com/neovide/neovide/releases/download/${NEOVIDE_TAG}/neovide-linux-x86_64.tar.gz" &&
			curl -fsSL -o "$NEOVIDE_TMP_DIR/neovide.svg" \
				"https://raw.githubusercontent.com/neovide/neovide/${NEOVIDE_TAG}/assets/neovide.svg" &&
			tar -xzf "$NEOVIDE_TMP_DIR/neovide.tar.gz" -C "$NEOVIDE_TMP_DIR" neovide; then
			install -Dm755 "$NEOVIDE_TMP_DIR/neovide" "$NEOVIDE_BIN"
			install -Dm644 "$NEOVIDE_TMP_DIR/neovide.svg" "$XDG_DATA_HOME/icons/hicolor/scalable/apps/neovide.svg"
			rm -rf "$NEOVIDE_TMP_DIR"
			okay_message "Neovide $NEOVIDE_TAG installed to $NEOVIDE_BIN."
		else
			rm -rf "$NEOVIDE_TMP_DIR"
			fail_message "Failed to download or extract Neovide."
		fi
	fi

	mkdir -p "$XDG_DATA_HOME/applications"
	cat >"$XDG_DATA_HOME/applications/neovide.desktop" <<-EOF
		[Desktop Entry]
		Type=Application
		Name=Neovide
		Comment=No Nonsense Neovim Client in Rust
		Exec=$NEOVIDE_BIN --no-stdin %F
		Icon=neovide
		Categories=Utility;TextEditor;
		Keywords=Text;Editor;
		MimeType=text/plain;application/x-shellscript;
		StartupNotify=true
		StartupWMClass=neovide
	EOF
	has_cmd update-desktop-database && update-desktop-database "$XDG_DATA_HOME/applications" &>/dev/null || true

	_link "${DOTFILES_DIR}/config/neovide" "${XDG_CONFIG_HOME}/neovide"
	_link "${DOTFILES_DIR}/config/nvim" "${XDG_CONFIG_HOME}/nvim"

	info_message "Installing Neovim plugins (including tabnv.nvim)..."
	if nvim --headless -c 'lua require("tabnv")' -c 'qa!' </dev/null >&6 2>&1 &&
		[ -d "$XDG_DATA_HOME/nvim/site/pack/core/opt/tabnv.nvim" ]; then
		okay_message "Neovim plugins installed."
	else
		warn_message "Plugin install failed; open nvim once to finish. Check $LOG_FILE for details."
	fi
fi

finish "GUI Editor installation complete!"

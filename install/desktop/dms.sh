#!/usr/bin/env bash
# ===============================================
# DankMaterialShell (DMS) + Hyprland Setup
# ===============================================
# Installs Hyprland, DMS and the Dux apps from the duxlabs COPRs, then
# offers to sync the user's tracked hypr/DMS customizations between this repo
# and the live machine.
#
# Never touches DMS-owned/regenerated files (dms/binds.lua, colors.lua,
# cursor.lua, layout.lua, windowrules.lua, outputs.lua -- each carries its
# own "auto-generated, do not edit manually" header) or the live
# ~/.config/DankMaterialShell directory's ownership/ACLs (it's shared with
# the `greeter` group so dms-greeter can read it -- see README.md). Only
# hyprland.lua + dms/binds-user.lua are symlinked; DankMaterialShell files
# are copied onto existing targets so their owner/group/ACL is preserved.
#
# Safe to re-run.
set -euo pipefail
IFS=$'\n\t'

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
source "${DOTFILES_DIR}/install/lib.sh"

LOG_FILE="${LOG_DIR}/dms.log"
init_log "$LOG_FILE"

ensure_gum

banner "DankMaterialShell + Hyprland Setup"

HYPR_CONFIG_DIR="${XDG_CONFIG_HOME}/hypr"
DMS_CONFIG_DIR="${XDG_CONFIG_HOME}/DankMaterialShell"
REPO_HYPR_DIR="${DOTFILES_DIR}/config/hypr"
REPO_DMS_DIR="${DOTFILES_DIR}/config/DankMaterialShell"

# --- 1. Install Hyprland + DMS + Dux apps from COPR ---
COPRS=(duxlabs/dms duxlabs/dux-repo sdegler/hyprland)
DUX_PACKAGES=(
	hyprland hyprland-uwsm xdg-desktop-portal-hyprland xdg-desktop-portal-gtk
	dms dms-cli dux-greeter dux-files dux-edit dux-calendar dux-icons dux-search dux-gop
	matugen quickshell cava qt6ct-kde adw-gtk3-theme khal
	fcitx5 fcitx5-gtk fcitx5-autostart
	gnome-keyring gnome-keyring-pam
)

if gum confirm "Install/update Hyprland, DMS and the Dux apps from COPR?"; then
	for repo in "${COPRS[@]}"; do
		sudo dnf copr enable -y "$repo" || warn_message "Failed to enable COPR ${repo}."
	done
	# qt6ct-kde ships the same files as plain qt6ct
	rpm -q qt6ct &>/dev/null && sudo dnf remove -y qt6ct
	# fcitx5-qt6 pins an exact qt6-qtbase version and lags Qt updates; optional (Qt6 has native text-input-v3)
	if sudo dnf install -y "${DUX_PACKAGES[@]}"; then
		sudo dnf install -y fcitx5-qt fcitx5-configtool \
			|| warn_message "fcitx5-qt/configtool not installable yet (Fedora Qt rebuild lag). Skipped."
		okay_message "Hyprland + DMS + Dux apps installed."
	else
		fail_message "Package install failed. Check ${LOG_FILE}."
	fi
	systemctl --user enable dms.service &>/dev/null || warn_message "Could not enable dms.service."
fi

# --- 2. Ensure the Hyprland/DMS config scaffold exists ---
if has_cmd dms && [[ ! -f "${HYPR_CONFIG_DIR}/hyprland.lua" ]]; then
	info_message "No existing Hyprland config found -- deploying DMS defaults..."
	dms setup headless --compositor hyprland --skip-existing \
		|| warn_message "dms setup headless failed. Check ${LOG_FILE}."
fi

# --- 2.5. Desktop integration (env, XDG menu, default apps, Qt theming) ---
_link "${DOTFILES_DIR}/config/environment.d/95-desktop.conf" "${XDG_CONFIG_HOME}/environment.d/95-desktop.conf"
_link "${DOTFILES_DIR}/config/menus/hyprland-applications.menu" "${XDG_CONFIG_HOME}/menus/hyprland-applications.menu"
_link "${DOTFILES_DIR}/config/uwsm/env-hyprland" "${XDG_CONFIG_HOME}/uwsm/env-hyprland"
_link "${DOTFILES_DIR}/config/xdg-desktop-portal/hyprland-portals.conf" "${XDG_CONFIG_HOME}/xdg-desktop-portal/hyprland-portals.conf"
has_cmd kbuildsycoca6 && XDG_MENU_PREFIX=hyprland- kbuildsycoca6 --noincremental &>/dev/null

# Copied entry-by-entry: apps rewrite mimeapps.list atomically, which breaks symlinks
if has_cmd xdg-mime; then
	while IFS='=' read -r mime app; do
		[[ -z "$mime" || "$mime" == \[* || -z "$app" ]] && continue
		xdg-mime default "$app" "$mime" || warn_message "xdg-mime failed for ${mime}"
	done < "${DOTFILES_DIR}/config/mimeapps.list"
	okay_message "Default applications applied."
fi

# qt6ct-kde: KDE apps load DMS's generated KColorScheme + Breeze style
QT6CT_CONF="${XDG_CONFIG_HOME}/qt6ct/qt6ct.conf"
ini_set() {
	local file="$1" key="$2" val="$3"
	if grep -q "^${key}=" "$file"; then
		sed -i "s|^${key}=.*|${key}=${val}|" "$file"
	else
		sed -i "/^\[Appearance\]/a ${key}=${val}" "$file"
	fi
}
mkdir -p "$(dirname "$QT6CT_CONF")"
[[ -f "$QT6CT_CONF" ]] || printf '[Appearance]\n' > "$QT6CT_CONF"
grep -q '^\[Appearance\]' "$QT6CT_CONF" || sed -i '1i [Appearance]' "$QT6CT_CONF"
ini_set "$QT6CT_CONF" color_scheme_path "${XDG_DATA_HOME}/color-schemes/DankMatugen.colors"
ini_set "$QT6CT_CONF" custom_palette true
ini_set "$QT6CT_CONF" style Breeze

# DMS's generated GTK colors only apply to adw-gtk3
GTK3_CONF="${XDG_CONFIG_HOME}/gtk-3.0/settings.ini"
if has_cmd gsettings; then
	gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark || warn_message "Could not set the GTK theme."
fi
[[ -f "$GTK3_CONF" ]] && sed -i 's/^gtk-theme-name=.*/gtk-theme-name=adw-gtk3-dark/' "$GTK3_CONF"

# Re-apply the current wallpaper so DMS re-runs matugen with the newly detected qt6ct/fcitx5/gtk templates
if has_cmd dms && WP="$(dms ipc call wallpaper get 2>/dev/null)" && [[ -f "$WP" ]]; then
	dms ipc call wallpaper set "$WP" &>/dev/null || true
fi

if [[ ! -d "$HYPR_CONFIG_DIR" ]]; then
	info_message "No ~/.config/hypr directory -- nothing to transplant."
	finish "DMS/Hyprland install step complete (config transplant skipped)."
fi

# --- 3. Config transplant ---
TRANSPLANT_MODE=$(gum choose --header "Sync hypr + DankMaterialShell config between dotfiles repo and this machine" \
	"Apply dotfiles -> live (fresh machine / after pulling repo changes)" \
	"Capture live -> dotfiles (after tweaking hyprland.lua/binds-user.lua by hand)" \
	"Skip config transplant")

apply_hypr() {
	[[ -f "${REPO_HYPR_DIR}/hyprland.lua" ]] \
		&& _link "${REPO_HYPR_DIR}/hyprland.lua" "${HYPR_CONFIG_DIR}/hyprland.lua"
	[[ -f "${REPO_HYPR_DIR}/dms/binds-user.lua" ]] \
		&& _link "${REPO_HYPR_DIR}/dms/binds-user.lua" "${HYPR_CONFIG_DIR}/dms/binds-user.lua"
}

capture_hypr() {
	mkdir -p "${REPO_HYPR_DIR}/dms"
	[[ -f "${HYPR_CONFIG_DIR}/hyprland.lua" ]] \
		&& cp "${HYPR_CONFIG_DIR}/hyprland.lua" "${REPO_HYPR_DIR}/hyprland.lua"
	[[ -f "${HYPR_CONFIG_DIR}/dms/binds-user.lua" ]] \
		&& cp "${HYPR_CONFIG_DIR}/dms/binds-user.lua" "${REPO_HYPR_DIR}/dms/binds-user.lua"
	okay_message "Captured hyprland.lua + binds-user.lua into ${REPO_HYPR_DIR}. Review with 'git -C ${DOTFILES_DIR} diff' and commit."
}

# DankMaterialShell/ is copy-based, never symlinked -- see header comment.
DMS_TRACKED_FILES=(settings.json plugin_settings.json firefox.css)
REPO_DMSCLI_DIR="${DOTFILES_DIR}/config/dms"
DMSCLI_CONFIG_DIR="${XDG_CONFIG_HOME}/dms"
DMSCLI_TRACKED_FILES=(clsettings.json)

apply_dms_shell() {
	mkdir -p "$DMS_CONFIG_DIR"
	for f in "${DMS_TRACKED_FILES[@]}"; do
		[[ -f "${REPO_DMS_DIR}/${f}" ]] || continue
		if [[ -f "${DMS_CONFIG_DIR}/${f}" ]]; then
			cp "${REPO_DMS_DIR}/${f}" "${DMS_CONFIG_DIR}/${f}"
		else
			install -m 0644 "${REPO_DMS_DIR}/${f}" "${DMS_CONFIG_DIR}/${f}"
		fi
		log "Applied DMS config: ${f}"
	done
	[[ -d "${REPO_DMS_DIR}/themes" ]] && cp -r "${REPO_DMS_DIR}/themes/." "${DMS_CONFIG_DIR}/themes/" 2>/dev/null

	if has_cmd dms && [[ -f "${REPO_DMS_DIR}/plugins.lock.json" ]]; then
		info_message "Restoring plugins from tracked plugins.lock.json..."
		dms plugins restore "${REPO_DMS_DIR}/plugins.lock.json" \
			|| warn_message "dms plugins restore failed. Check ${LOG_FILE}."
	fi
	# Local (non-registry) plugins are symlinked; registry plugins come from plugins.lock.json
	for d in "${REPO_DMS_DIR}"/plugins/*/; do
		[[ -d "$d" ]] && _link "${d%/}" "${DMS_CONFIG_DIR}/plugins/$(basename "$d")"
	done
	mkdir -p "$DMSCLI_CONFIG_DIR"
	for f in "${DMSCLI_TRACKED_FILES[@]}"; do
		[[ -f "${REPO_DMSCLI_DIR}/${f}" ]] && cp "${REPO_DMSCLI_DIR}/${f}" "${DMSCLI_CONFIG_DIR}/${f}"
	done
	warn_message "settings.json may contain machine-specific values (e.g. screenPreferences.lockScreen monitor names) -- verify after applying on a different machine."
}

capture_dms_shell() {
	mkdir -p "$REPO_DMS_DIR"
	for f in "${DMS_TRACKED_FILES[@]}"; do
		[[ -f "${DMS_CONFIG_DIR}/${f}" ]] && cp "${DMS_CONFIG_DIR}/${f}" "${REPO_DMS_DIR}/${f}"
	done
	mkdir -p "$REPO_DMSCLI_DIR"
	for f in "${DMSCLI_TRACKED_FILES[@]}"; do
		[[ -f "${DMSCLI_CONFIG_DIR}/${f}" ]] && cp "${DMSCLI_CONFIG_DIR}/${f}" "${REPO_DMSCLI_DIR}/${f}"
	done
	if [[ -d "${DMS_CONFIG_DIR}/themes" ]]; then
		mkdir -p "${REPO_DMS_DIR}/themes"
		cp -r "${DMS_CONFIG_DIR}/themes/." "${REPO_DMS_DIR}/themes/"
	fi
	if has_cmd dms; then
		dms plugins lock -o "${REPO_DMS_DIR}/plugins.lock.json" \
			|| warn_message "dms plugins lock failed. Check ${LOG_FILE}."
	fi
	okay_message "Captured DankMaterialShell config into ${REPO_DMS_DIR}. Review with 'git -C ${DOTFILES_DIR} diff' and commit."
}

case "$TRANSPLANT_MODE" in
"Apply dotfiles -> live"*)
	apply_hypr
	apply_dms_shell
	;;
"Capture live -> dotfiles"*)
	capture_hypr
	capture_dms_shell
	;;
*)
	info_message "Skipped config transplant."
	;;
esac

info_message "If you use greetd/dms-greeter, re-run greetd.sh to sync the greeter's monitor layout and gnome-keyring wiring."
finish "DankMaterialShell + Hyprland setup complete."

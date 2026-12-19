#!/usr/bin/env bash
# ===============================================
# Strip KDE Plasma, keep a few standalone KDE apps
# ===============================================
# Never uses `dnf group/environment remove`: kde-desktop-environment owns the
# core/standard/hardware-support groups and would take the base system with it.
set -euo pipefail
IFS=$'\n\t'

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
source "${DOTFILES_DIR}/install/lib.sh"

LOG_FILE="${LOG_DIR}/remove-kde.log"
init_log "$LOG_FILE"

ensure_gum

banner "Remove KDE Plasma"

KDE_KEEP=(
	okular gwenview ark kde-partitionmanager kdeconnectd kde-cli-tools
	breeze-cursor-theme plasma-breeze-qt6 kf6-kimageformats
)

# Non-KDE packages the KDE groups pulled in as deps; clean_requirements_on_remove would take them
SYSTEM_KEEP=(
	redhat-menus tuned tuned-ppd xrandr xsettingsd wayland-utils ddcutil i2c-tools lm_sensors
	bluez-obexd bolt uresourced udev-hid-bpf hdparm kernel-tools usermode lsb_release nss-tools
	gnupg2-scdaemon gnupg2-smime
	NetworkManager-openconnect NetworkManager-vpnc NetworkManager-l2tp NetworkManager-libreswan NetworkManager-pptp
	google-noto-sans-fonts google-noto-serif-fonts google-noto-sans-mono-fonts source-foundry-hack-fonts
)

KDE_PATTERN='^(kf[56]-|kcm-|kdiagram|plasma|libplasma|kde|kio|kwin|akonadi|breeze|qqc2|oxygen|ocean|kwallet|pam-kwallet|polkit-kde|xdg-desktop-portal-kde|kwayland|layer-shell-qt|kscreen|libkscreen|kactivit|kglobalacc|kpipewire|libkworkspace|libksysguard|ksystemstats|kmenuedit|kinfocenter|powerdevil|milou|kdecoration|desktop-backgrounds-kde|f[0-9]+-backgrounds-kde|imsettings-plasma|kdsoap|kaccounts|signon-kwallet|krdp|krfb|krdc|discover|aurorae|bluedevil|colord-kde|flatpak-kcm|ffmpegthumbs|filelight|dolphin|konsole|kate|kwrite|spectacle|elisa|dragon|kamera|kamoso|kolourpaint|kcalc|kcharselect|kdialog|kfind|khelpcenter|kjournald|kleopatra|kmail|kontact|korganizer|kaddressbook|akregator|kmahjongg|kmines|kpat|kmouth|neochat|qrca|skanpage|ksshaskpass|kunifiedpush|keditbookmarks|kdnssd|xwaylandvideobridge|baloo|libkdepim|libkdegames|libkmahjongg|libkleo|libksieve|libgravatar|libkgapi|libksane|ksanecore|libkcddb|libkcompactdisc|libkdcraw|kimap|kldap|kmbox|ksmtp|ktnef|kpkpass|kitinerary|kidentitymanagement|kmailtransport|kontactinterface|kpimtextedit|ktextaddons|kcalutils|calendarsupport|eventviews|incidenceeditor|grantlee|mailcommon|mailimporter|messagelib|mimetreeparser|pimcommon|pim-|audiocd-kio|knighttime|kxkb2locale|kirigami-app-components|kquickimageeditor|kpmcore|libreoffice-kf6|kdesu|kwrited)'

if ! rpm -q plasma-workspace &>/dev/null; then
	sudo dnf install -y "${SYSTEM_KEEP[@]}" || warn_message "Some SYSTEM_KEEP packages failed to install."
	finish "plasma-workspace not installed. Nothing to remove."
fi

gum confirm "Remove KDE Plasma (keeping: ${KDE_KEEP[*]})?" || finish "Skipped KDE removal."

sudo dnf install -y "${SYSTEM_KEEP[@]}" || warn_message "Some SYSTEM_KEEP packages failed to install."
sudo dnf mark user "${KDE_KEEP[@]}" "${SYSTEM_KEEP[@]}" || warn_message "dnf mark user failed for some kept packages."

# fedora-release-identity-kde-desktop owns /etc/dnf/protected.d/plasma-desktop.conf
if rpm -q fedora-release-kde-desktop &>/dev/null; then
	info_message "Swapping fedora-release-kde-desktop for generic fedora-release..."
	sudo dnf swap -y fedora-release-kde-desktop fedora-release --allowerasing \
		|| fail_message "Release package swap failed. Check ${LOG_FILE}."
fi

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

dnf repoquery --installed --providers-of=requires --recursive --qf '%{name}\n' "${KDE_KEEP[@]}" 2>/dev/null \
	| cat - <(printf '%s\n' "${KDE_KEEP[@]}") | sort -u > "${WORK}/keep"
rpm -qa --qf '%{name}\n' | grep -E "$KDE_PATTERN" | grep -vE '^(kde-filesystem|kf6-filesystem)$' | sort -u > "${WORK}/kde"
comm -23 "${WORK}/kde" "${WORK}/keep" > "${WORK}/remove"

if [[ ! -s "${WORK}/remove" ]]; then
	finish "No KDE packages left to remove."
fi

mapfile -t REMOVE < "${WORK}/remove"
info_message "${#REMOVE[@]} packages selected. Resolving transaction..."
dnf remove --assumeno "${REMOVE[@]}" 2>&1 | tee "${WORK}/dry" | sed -n '/^Transaction Summary/,$p' || true

if grep -qE '^ (okular|gwenview|ark|kde-partitionmanager|kdeconnectd|firefox|NetworkManager|pipewire|kernel-core|systemd|dnf5) ' "${WORK}/dry"; then
	fail_message "Transaction would remove a protected package. Aborting; see ${WORK}/dry in ${LOG_FILE}."
fi
cat "${WORK}/dry" >&6

gum confirm "Proceed with removing these packages?" || finish "Aborted before removal."
sudo dnf remove -y "${REMOVE[@]}" || fail_message "dnf remove failed. Check ${LOG_FILE}."

for p in "${KDE_KEEP[@]}"; do
	rpm -q "$p" &>/dev/null || warn_message "Kept package ${p} is no longer installed."
done

# Move Plasma-only user state aside (kdeglobals stays: KDE apps read colors from it)
BACKUP="${XDG_STATE_HOME}/kde-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP"
shopt -s nullglob
for f in "${XDG_CONFIG_HOME}"/{plasma*,kwin*,kscreenlocker*,ksmserver*,kactivitymanagerd*,powerdevil*,kded*,krunner*,baloo*,kglobalshortcuts*,khotkeys*,kxkb*,ksplash*,startkderc,systemsettingsrc} \
	"${XDG_DATA_HOME}"/{plasma*,kactivitymanagerd,kwin,baloo,akonadi*}; do
	[[ -e "$f" ]] && mv "$f" "$BACKUP/"
done
shopt -u nullglob
rmdir "$BACKUP" 2>/dev/null || info_message "Plasma user state moved to ${BACKUP}."

finish "KDE Plasma removed. Reboot to finish."

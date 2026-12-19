import QtQuick
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Modules.Plugins
import qs.Modals.Common

// Confirm Power Actions -- daemon plugin (instantiated once).
//
// Exposes reboot/poweroff/logout/suspend over IPC (`dms ipc call
// confirmPowerActions <action>`), each backed by DMS's own ConfirmModal --
// the same reusable dialog component the rest of the shell uses -- so the
// confirmation looks and behaves like native DMS UI (error-colored confirm on reboot/poweroff
// button, Hyprland keyboard-focus grab, Tab/arrow-key navigation, Escape to
// cancel) instead of a plain zenity dialog.
//
// Meant to be bound directly to Hyprland keybinds, e.g.:
//   bind = SUPER SHIFT, E, exec, dms ipc call confirmPowerActions logout
//   bind = SUPER CTRL,  X, exec, dms ipc call confirmPowerActions reboot
//   bind = SUPER SHIFT, X, exec, dms ipc call confirmPowerActions poweroff
//   bind = SUPER ALT,   X, exec, dms ipc call confirmPowerActions suspend
PluginComponent {
    id: root

    ConfirmModal {
        id: rebootModal
    }

    ConfirmModal {
        id: poweroffModal
    }

    ConfirmModal {
        id: logoutModal
    }

    ConfirmModal {
        id: suspendModal
    }

    IpcHandler {
        target: "confirmPowerActions"

        function reboot(): string {
            rebootModal.showWithOptions({
                "title": I18n.tr("Reboot"),
                "message": I18n.tr("Reboot the system now?"),
                "danger": true,
                "onConfirm": () => SessionService.reboot()
            });
            return "REBOOT_CONFIRM_SHOWN";
        }

        function poweroff(): string {
            poweroffModal.showWithOptions({
                "title": I18n.tr("Power Off"),
                "message": I18n.tr("Shut down the system now?"),
                "danger": true,
                "onConfirm": () => SessionService.poweroff()
            });
            return "POWEROFF_CONFIRM_SHOWN";
        }

        function logout(): string {
            logoutModal.showWithOptions({
                "title": I18n.tr("Log Out"),
                "message": I18n.tr("Log out of this session?"),
                "onConfirm": () => SessionService.logout()
            });
            return "LOGOUT_CONFIRM_SHOWN";
        }

        function suspend(): string {
            suspendModal.showWithOptions({
                "title": I18n.tr("Suspend"),
                "message": I18n.tr("Suspend the system now?"),
                "onConfirm": () => SessionService.suspend()
            });
            return "SUSPEND_CONFIRM_SHOWN";
        }
    }

    Component.onCompleted: console.info("Confirm Power Actions: Plugin loaded")
}

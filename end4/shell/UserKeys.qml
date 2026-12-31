import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.services

// What my shortcuts need and the shell has no command for.
Scope {
    id: root

    function latest() {
        const shown = Notifications.popupList;
        const list = shown.length > 0 ? shown : Notifications.list;
        return list.length > 0 ? list[list.length - 1] : null;
    }

    IpcHandler {
        target: "notifications"

        function invoke(): void {
            const last = root.latest();
            if (!last) return;
            const action = last.actions.find(a => a.identifier === "default") ?? last.actions[0];
            if (action) Notifications.attemptInvokeAction(last.notificationId, action.identifier);
        }
        function dismiss(): void {
            const last = root.latest();
            if (last) Notifications.discardNotification(last.notificationId);
        }
        function dismissAll(): void {
            Notifications.discardAllNotifications();
        }
        // Older notifications are listed in the right sidebar.
        function restore(): void {
            GlobalStates.sidebarRightOpen = !GlobalStates.sidebarRightOpen;
        }
        function toggleQuiet(): void {
            Notifications.silent = !Notifications.silent;
        }
    }

    // Shows a level that brightnessctl has just set, without setting it again.
    IpcHandler {
        target: "backlight"

        function follow(percent: int): void {
            const monitor = Brightness.monitors.find(m => !m.isDdc);
            if (!monitor) return;
            monitor.following = true;
            monitor.brightness = percent / 100;
            Brightness.brightnessChanged();
        }
    }
}

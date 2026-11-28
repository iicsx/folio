pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Services.UPower

QtObject {
    id: notices
    property bool quiet: false
    property var history: []
    property int missed: 0
    readonly property var live: server.trackedNotifications
    function clear(): void {
        history = [];
        missed = 0;
    }
    function forget(index: int): void {
        history = history.filter((_, i) => i !== index);
    }
    property bool warned25: false
    property bool warned10: false
    function checkBattery(): void {
        const battery = UPower.displayDevice;
        if (!battery.isPresent)
            return;

        const percentage = battery.percentage * 100;
        const discharging = battery.state === 2;
        if (!discharging || percentage > 25) {
            warned25 = false;
            warned10 = false;
            return;
        }
        if (percentage > 10)
            warned10 = false;
        if (!warned25) {
            warned25 = true;
            Quickshell.execDetached(["notify-send", "--urgency=normal", "Battery low", "Battery is at " + Math.round(percentage) + "%."]);
        }
        if (percentage <= 10 && !warned10) {
            warned10 = true;
            Quickshell.execDetached(["notify-send", "--urgency=critical", "Battery critically low", "Battery is at " + Math.round(percentage) + "%."]);
        }
    }
    property Timer batteryCheck: Timer {
        interval: 30000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: notices.checkBattery()
    }
    property NotificationServer server: NotificationServer {
        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        imageSupported: true
        onNotification: notification => {
            const critical = notification.urgency === NotificationUrgency.Critical;
            if (!notification.transient) {
                notices.history = [{
                        app: notification.appName || "notification",
                        summary: notification.summary,
                        body: notification.body,
                        icon: notification.appIcon,
                        time: Date.now(),
                        critical: critical
                    }].concat(notices.history).slice(0, 40);
            }
            notification.tracked = critical || !notices.quiet;
            if (!notification.tracked && !notification.transient)
                notices.missed++;
        }
    }
}

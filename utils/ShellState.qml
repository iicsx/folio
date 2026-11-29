pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../views"

QtObject {
    id: root
    property bool asking: false
    property string about: "anything"
    property var screen: null
    property bool locked: false
    property bool keys: false
    property bool sessionManager: false
    property bool sideMenuOpen: false
    signal brightnessRefreshRequested()
    property var menuItem: null
    property var menuScreen: null
    property real menuX: 0
    function openMenu(item, onScreen, x: real): void {
        asking = false;
        menuScreen = onScreen;
        menuX = x;
        menuItem = item;
    }
    readonly property var views: ["orbit", "dial", "numeral", "plate", "words"]
    property string view: "orbit"
    property Process brightnessProcess: Process {
        command: ["brightnessctl", "set", "+5%"]
        running: false
        onExited: root.brightnessRefreshRequested()
    }
    property Timer sleepInhibitorRelease: Timer {
        interval: 1000
        onTriggered: root.sleepInhibitor.running = false
    }
    property Process sleepInhibitor: Process {
        command: ["systemd-inhibit", "--what=sleep", "--mode=delay", "--who=Folio", "--why=Activating the session lock before sleep", "--", "sleep", "infinity"]
        running: true
    }
    property Process sleepMonitor: Process {
        command: ["dbus-monitor", "--system", "type='signal',interface='org.freedesktop.login1.Manager',member='PrepareForSleep'"]
        running: true
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: data => {
                const line = data.trim();
                if (line === "boolean true") {
                    root.locked = true;
                    root.sleepInhibitorRelease.restart();
                } else if (line === "boolean false") {
                    root.sleepInhibitorRelease.stop();
                    root.sleepInhibitor.running = true;
                }
            }
        }
    }
    function setBrightnessCommand(args: var): void {
        if (brightnessProcess.running)
            return;
        brightnessProcess.command = args;
        brightnessProcess.running = true;
    }
    function show(name: string): void {
        let at = views.indexOf(view);
        if (name === "next")
            at = (at + 1) % views.length;
        else if (name === "prev")
            at = (at + views.length - 1) % views.length;
        else if (views.includes(name))
            at = views.indexOf(name);
        else
            return;
        view = views[at];
        viewFile.setText(view);
    }
    property FileView viewFile: FileView {
        path: Quickshell.statePath("view")
        printErrors: false
        onLoaded: {
            const kept = text().trim();
            if (root.views.includes(kept))
                root.view = kept;
        }
    }
    readonly property var focusedScreen: Quickshell.screens.find(s => s.name === Desktop.focusedMonitor) || Quickshell.screens[0]
    function ask(what: string): void {
        if (asking && about === what) {
            asking = false;
            return;
        }
        about = what;
        keys = false;
        menuItem = null;
        if (asking)
            return;
        screen = focusedScreen;
        asking = true;
    }
    function close(): void {
        asking = false;
    }
    signal missedWanted(var onScreen)
    function showMissed(onScreen): void {
        missedWanted(onScreen);
    }
    property IpcHandler ipc: IpcHandler {
        target: "shell"
        function launcher(): void {
            root.ask("anything");
        }
        function clipboard(): void {
            root.ask("clipboard");
        }
        function lock(): void {
            root.asking = false;
            root.menuItem = null;
            root.locked = true;
        }
        function unlock(): void {
            root.locked = false;
        }
        function close(): void {
            root.close();
        }
        function view(name: string): void {
            root.show(name);
        }
        function keys(): void {
            root.asking = false;
            root.menuItem = null;
            root.keys = !root.keys;
        }
        function session(): void {
            root.asking = false;
            root.keys = false;
            root.menuItem = null;
            root.sessionManager = true;
        }
        function brightnessUp(): void {
            root.sideMenuOpen = true;
            root.setBrightnessCommand(["brightnessctl", "set", "+5%"]);
        }
        function brightnessDown(step: string): void {
            root.sideMenuOpen = true;
            const amount = String(step || "5%");
            if (!/^[0-9]+%$/.test(amount)) {
                console.warn("Folio brightness: expected a percentage such as 5%");
                return;
            }
            root.setBrightnessCommand(["brightnessctl", "set", amount + "-"]);
        }
    }
}

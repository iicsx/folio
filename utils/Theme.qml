pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root
    property var config: ({})
    readonly property var colors: config.colors || ({})
    readonly property color bg: colors.bg || "#1b1b1b"
    readonly property color fg: colors.fg || "#e6e1d5"
    readonly property color dim: colors.dim || "#8b877d"
    readonly property color faint: colors.surface_alt || "#343330"
    readonly property color signal: colors.red || "#ff4a2b"
    readonly property string mono: "Departure Mono"
    readonly property string serif: "Newsreader"
    readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")
    readonly property string configPath: configHome + "/folio/folio.lua"
    readonly property string stateHome: Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")

    function unit(screen): real {
        return screen ? Math.min(1, screen.height / 1440) : 1;
    }
    function small(screen): int {
        return !screen || screen.height >= 1300 ? 30 : 15;
    }

    property Process configLoader: Process {
        command: ["lua", Quickshell.shellDir + "/src/config-json.lua", root.configPath]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.config = JSON.parse(text);
                } catch (error) {
                    console.warn("Folio config:", error);
                }
            }
        }
        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim().length > 0)
                    console.warn("Folio config:", text.trim());
            }
        }
    }

    property FileView configWatcher: FileView {
        path: root.configPath
        watchChanges: true
        printErrors: false
        onFileChanged: {
            configLoader.running = false;
            configLoader.running = true;
        }
    }
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: root
    property var values: ({})
    readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")
    readonly property string configPath: configHome + "/folio/folio.lua"
    readonly property string stateHome: Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")

    property Process configLoader: Process {
        command: ["lua", Quickshell.shellDir + "/src/config-json.lua", root.configPath]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.values = JSON.parse(text);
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

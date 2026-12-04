pragma ComponentBehavior: Bound
import QtQuick
import "../utils"
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

PanelWindow {
    id: session
    screen: ShellState.focusedScreen
    readonly property real u: Theme.unit(screen)
    readonly property var actions: [
        { name: "Lock", command: "lock", icon: "system-lock-screen", glyph: "▣" },
        { name: "Logout", command: "logout", icon: "system-log-out", glyph: "⇥" },
        { name: "Reboot", command: "reboot", icon: "system-reboot", glyph: "↻" },
        { name: "Shutdown", command: "shutdown", icon: "system-shutdown", glyph: "⏻" }
    ]
    property int selected: actions.length - 1

    anchors {
        left: true
        right: true
        top: true
        bottom: true
    }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: ShellState.sessionManager
    mask: visible ? null : nothing
    Region { id: nothing }
    WlrLayershell.namespace: "folio"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    function close(): void {
        ShellState.sessionManager = false;
    }
    function activate(command: string): void {
        close();
        switch (command) {
        case "shutdown":
            Quickshell.execDetached(["systemctl", "poweroff"]);
            break;
        case "reboot":
            Quickshell.execDetached(["systemctl", "reboot"]);
            break;
        case "logout":
            Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.exit()"]);
            break;
        case "lock":
            ShellState.locked = true;
            break;
        }
    }
    onVisibleChanged: {
        if (visible) {
            selected = actions.length - 1;
            catcher.forceActiveFocus();
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.48
        MouseArea {
            anchors.fill: parent
            onClicked: session.close()
        }
    }

    Item {
        id: catcher
        anchors.fill: parent
        focus: true
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape) {
                session.close();
            } else if (event.key === Qt.Key_Left) {
                session.selected = (session.selected + session.actions.length - 1) % session.actions.length;
            } else if (event.key === Qt.Key_Right) {
                session.selected = (session.selected + 1) % session.actions.length;
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                session.activate(session.actions[session.selected].command);
            } else {
                return;
            }
            event.accepted = true;
        }
    }

    Rectangle {
        anchors.centerIn: parent
        width: Math.min(680 * session.u, parent.width - 40 * session.u)
        height: 190 * session.u
        color: Theme.bg
        border.width: 1
        border.color: Theme.faint
        Row {
            anchors.centerIn: parent
            spacing: 12 * session.u
            Repeater {
                model: session.actions
                Rectangle {
                    id: choice
                    required property var modelData
                    required property int index
                    width: 148 * session.u
                    height: 150 * session.u
                    color: session.selected === index ? Theme.faint : "transparent"
                    Column {
                        anchors.centerIn: parent
                        spacing: 12 * session.u
                        Item {
                            width: 48 * session.u
                            height: 48 * session.u
                            anchors.horizontalCenter: parent.horizontalCenter
                            IconImage {
                                anchors.fill: parent
                                source: Quickshell.hasThemeIcon(choice.modelData.icon) ? Quickshell.iconPath(choice.modelData.icon) : ""
                                visible: source.toString().length > 0
                            }
                            Text {
                                anchors.fill: parent
                                visible: !Quickshell.hasThemeIcon(choice.modelData.icon)
                                text: choice.modelData.glyph
                                color: session.selected === choice.index ? Theme.fg : Theme.dim
                                font.pixelSize: 42 * session.u
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: choice.modelData.name
                            color: session.selected === choice.index ? Theme.fg : Theme.dim
                            font.family: Theme.mono
                            font.pixelSize: 15 * session.u
                            font.capitalization: Font.AllUppercase
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: session.selected = choice.index
                        onClicked: session.activate(choice.modelData.command)
                    }
                }
            }
        }
    }
}

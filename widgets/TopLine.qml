pragma ComponentBehavior: Bound
import QtQuick
import "../utils"
import "../views"
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import QtQuick.Effects
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import "../src/RailLogic.js" as RailLogic
import "../src/Logic.js" as Logic

PanelWindow {
    id: line
    readonly property real u: Theme.unit(screen)
    readonly property string here: Desktop.showing[screen.name] ?? ""
    readonly property var desks: RailLogic.workspaceNames(Desktop.workspaces, screen.name, Desktop.occupied)
    readonly property var lit: Desktop.windows.find(w => w.focused) ?? null
    readonly property var player: Media.player
    readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
    property string tip: ""
    property real tipX: 0
    property real tipY: 0
    property bool trayOpen: false
    anchors {
        left: true
        right: true
        top: true
    }
    implicitHeight: 60 * u
    color: "transparent"
    WlrLayershell.namespace: "folio"
    WlrLayershell.layer: WlrLayer.Bottom
    PwObjectTracker {
        objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
    }
    onDesksChanged: Desktop.noteWaiting(Desktop.workspaces.filter(w => w.urgent).map(w => w.name))

    Row {
        id: who
        x: 36 * line.u
        anchors.verticalCenter: parent.verticalCenter
        spacing: 14 * line.u
        readonly property var words: line.lit ? Logic.inFocus(line.lit.app, line.lit.title) : ["", ""]
        Bracketed {
            screen: line.screen
            visible: text.length > 0
            label: who.words[0]
        }
        Bracketed {
            screen: line.screen
            lit: false
            visible: text.length > 0
            width: Math.min(implicitWidth, line.width * 0.14)
            elide: Text.ElideRight
            label: who.words[1]
        }
        Bracketed {
            screen: line.screen
            visible: !line.lit
            label: "null"
        }
    }

    Row {
        id: deskRow
        readonly property real gap: 48 * line.u
        x: Math.round(Math.max(who.x + who.width + gap, Math.min((line.width - width) / 2, status.x - gap - width)))
        anchors.verticalCenter: parent.verticalCenter
        spacing: 38 * line.u
        Repeater {
            id: deskItems
            model: line.desks
            Item {
                id: desk
                required property string modelData
                readonly property bool current: modelData === line.here
                readonly property var entry: Desktop.workspaces.find(w => w.name === modelData)
                width: label.width
                height: label.height
                Row {
                    id: label
                    spacing: 6 * line.u
                    Bracketed {
                        id: name
                        screen: line.screen
                        lit: desk.current || !!desk.entry?.urgent
                        outsidePrefix: desk.modelData === "special:special" ? "" : desk.modelData.replace(/[0-9]/g, d => "⁰¹²³⁴⁵⁶⁷⁸⁹"[Number(d)]) + " "
                        label: (desk.modelData === "special:special" ? "s:s " : "") + Logic.deskName(Desktop.windows, desk.modelData)
                    }
                    Rectangle {
                        visible: !!desk.entry?.urgent
                        anchors.verticalCenter: parent.verticalCenter
                        width: 8 * line.u
                        height: width
                        radius: width / 2
                        color: Theme.signal
                        SequentialAnimation on opacity {
                            running: !!desk.entry?.urgent
                            loops: Animation.Infinite
                            NumberAnimation {
                                to: 0.25
                                duration: 900
                                easing.type: Easing.InOutSine
                            }
                            NumberAnimation {
                                to: 1
                                duration: 900
                                easing.type: Easing.InOutSine
                            }
                        }
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -10 * line.u
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.focus({ workspace = " + JSON.stringify(desk.modelData) + " })"])
                }
            }
        }
    }

    Rectangle {
        readonly property Item under: {
            line.desks;
            return deskItems.count > 0 ? deskItems.itemAt(line.desks.indexOf(line.here)) : null;
        }
        visible: under !== null
        x: deskRow.x + (under ? under.x : 0)
        y: deskRow.y + deskRow.height + 3 * line.u
        width: under ? under.width : 0
        height: 1
        color: Theme.fg
        Behavior on x {
            NumberAnimation {
                duration: 220
                easing.type: Easing.OutCubic
            }
        }
        Behavior on width {
            NumberAnimation {
                duration: 220
                easing.type: Easing.OutCubic
            }
        }
    }

    Row {
        id: status
        anchors {
            right: parent.right
            rightMargin: 36 * line.u
            verticalCenter: parent.verticalCenter
        }
        spacing: 26 * line.u
        Row {
            visible: line.player !== null
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10 * line.u
            Bracketed {
                id: playWord
                anchors.verticalCenter: parent.verticalCenter
                screen: line.screen
                lit: false
                label: line.player?.isPlaying ? "playing" : "paused"
            }
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 10 * line.u
                height: width
                radius: width / 2
                color: line.player?.isPlaying ? Theme.fg : "transparent"
                border {
                    width: 1
                    color: Theme.fg
                }
            }
            Bracketed {
                anchors.baseline: playWord.baseline
                screen: line.screen
                link: true
                width: Math.min(implicitWidth, 300 * line.u)
                elide: Text.ElideRight
                label: line.player?.trackTitle || line.player?.identity || ""
                onPressed: event => {
                    if (event.button === Qt.RightButton)
                        line.player.next();
                    else if (event.button === Qt.MiddleButton)
                        line.player.previous();
                    else
                        line.player.togglePlaying();
                }
            }
        }
        Rectangle {
            id: trayButton
            visible: SystemTray.items.values.length > 0
            anchors.verticalCenter: parent.verticalCenter
            width: 38 * line.u
            height: width
            color: "transparent"
            border.width: 0
            IconImage {
                anchors.fill: parent
                anchors.margins: 7 * line.u
                source: line.trayOpen ? Qt.resolvedUrl("../icons/ChevronDown.svg") : Qt.resolvedUrl("../icons/ChevronUp.svg")
                opacity: trayHover.containsMouse ? 1 : 0.55
            }
            MouseArea {
                id: trayHover
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: line.trayOpen = !line.trayOpen
            }
        }
        Bracketed {
            anchors.verticalCenter: parent.verticalCenter
            screen: line.screen
            color: Logic.batteryColor(
                UPower.displayDevice.percentage,
                UPower.displayDevice.state === UPowerDeviceState.Charging,
                Config.values.battery,
                Theme)
            visible: UPower.displayDevice.isPresent
            label: (UPower.displayDevice.state === UPowerDeviceState.Charging ? "+ " : "bat ") + Math.round(UPower.displayDevice.percentage * 100) + "%"
        }
        Bracketed {
            anchors.verticalCenter: parent.verticalCenter
            screen: line.screen
            link: true
            lit: !line.audio?.muted
            label: line.audio ? (line.audio.muted ? "muted" : "vol " + Math.round(line.audio.volume * 100)) : "vol —"
            onPressed: event => {
                if (event.button === Qt.RightButton)
                    Quickshell.execDetached(["pavucontrol"]);
                else if (line.audio)
                    line.audio.muted = !line.audio.muted;
            }
            property real turned: 0
            onWheeled: event => {
                if (!line.audio)
                    return;
                turned += event.angleDelta.y;
                const notches = turned > 0 ? Math.floor(turned / 120) : Math.ceil(turned / 120);
                if (notches === 0)
                    return;
                turned -= notches * 120;
                line.audio.volume = Math.max(0, Math.min(1.5, Math.round(line.audio.volume * 100 + notches * 2) / 100));
            }
        }
    }

    PanelWindow {
        id: trayPopup
        screen: line.screen
        anchors {
            left: true
            right: true
            top: true
            bottom: true
        }
        WlrLayershell.namespace: "folio-tray-overlay"
        WlrLayershell.layer: WlrLayer.Overlay
        readonly property real contentWidth: Math.min(6, SystemTray.items.values.length) * 38 * line.u + 20 * line.u
        readonly property real contentHeight: Math.ceil(SystemTray.items.values.length / 6) * 38 * line.u + 20 * line.u
        readonly property real contentX: Math.round(Math.max(8, Math.min(screen.width - contentWidth - 8, line.width - 36 * line.u - status.width + trayButton.x + trayButton.width - contentWidth)))
        visible: line.trayOpen && SystemTray.items.values.length > 0 && ShellState.menuItem === null
        color: "transparent"
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onClicked: line.trayOpen = false
        }
        Rectangle {
            x: trayPopup.contentX
            width: trayPopup.contentWidth
            height: trayPopup.contentHeight
            color: Theme.bg
            border.width: 1
            border.color: Theme.fg
            Grid {
                id: trayGrid
                anchors.centerIn: parent
                columns: 6
                spacing: 6 * line.u
                Repeater {
                    model: SystemTray.items
                    Item {
                        id: tray
                        required property var modelData
                        readonly property bool open: ShellState.menuItem === modelData
                        width: 32 * line.u
                        height: 32 * line.u
                        IconImage {
                            id: picture
                            anchors.centerIn: parent
                            implicitSize: 22 * line.u
                            source: tray.modelData.icon
                            visible: false
                        }
                        MultiEffect {
                            anchors.fill: picture
                            source: picture
                            saturation: over.containsMouse || tray.open ? 0 : -1
                            opacity: over.containsMouse || tray.open ? 1 : 0.8
                        }
                        Rectangle {
                            visible: tray.open
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: -1
                            width: parent.width
                            height: 1
                            color: Theme.fg
                        }
                        MouseArea {
                            id: over
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                            cursorShape: Qt.PointingHandCursor
                            onEntered: {
                                line.tip = RailLogic.trayTip(tray.modelData);
                                line.tipX = trayPopup.contentX + (trayPopup.contentWidth - trayGrid.width) / 2 + tray.mapToItem(trayGrid, tray.width / 2, 0).x;
                                line.tipY = trayPopup.contentHeight;
                            }
                            onExited: line.tip = ""
                            onClicked: event => {
                                line.tip = "";
                                if (Config.values.tray && !Config.values.tray.keep_open_on_menu)
                                  line.trayOpen = false;

                                if (event.button === Qt.MiddleButton) {
                                    tray.modelData.secondaryActivate();
                                } else if (event.button === Qt.RightButton) {
                                    ShellState.menuItem = tray.modelData;
                                    ShellState.menuX = line.tipX + tray.width;
                                } else if (event.button === Qt.LeftButton && !tray.modelData.onlyMenu) {
                                    tray.modelData.activate();
                                } else if (tray.modelData.hasMenu) {
                                    ShellState.openMenu(tray.modelData, line.screen, tray.mapToItem(line, tray.width, 0).x);
                                }
                            }
                            onWheel: event => tray.modelData.scroll(event.angleDelta.y, false)
                        }
                    }
                }
            }
        }
    }

    PopupWindow {
        anchor.window: line
        anchor.rect.x: Math.round(Math.max(8, Math.min(line.width - implicitWidth - 8, line.tipX - implicitWidth / 2)))
        anchor.rect.y: line.height + line.tipY
        implicitWidth: Math.ceil(name.implicitWidth + 28 * line.u)
        implicitHeight: Math.ceil(name.implicitHeight + 18 * line.u)
        visible: line.tip.length > 0 && ShellState.menuItem === null
        color: Theme.bg
        Rectangle {
            anchors.fill: parent
            color: Theme.bg
            border {
                width: 1
                color: Theme.faint
            }
        }
        Bracketed {
            id: name
            anchors.centerIn: parent
            screen: line.screen
            label: line.tip
        }
    }
}

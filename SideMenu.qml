pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.Pipewire

Scope {
    id: side
    readonly property var screen: ShellState.focusedScreen
    readonly property real u: Theme.unit(screen)
    readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
    property int brightness: 0
    property bool brightnessKnown: false

    function showForActivity(): void {
        ShellState.sideMenuOpen = true;
        closeTimer.restart();
    }
    function setBrightness(value: real): void {
        const percent = Math.max(1, Math.min(100, Math.round(value)));
        Quickshell.execDetached(["brightnessctl", "set", percent + "%"]);
        showForActivity();
    }
    PwObjectTracker {
        objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
    }
    Connections {
        target: side.audio
        function onVolumeChanged(): void {
            volumeSlider.value = Math.min(1, side.audio.volume);
            side.showForActivity();
        }
        function onMutedChanged(): void { side.showForActivity(); }
    }
    onBrightnessChanged: {
        brightnessSlider.value = brightness;
        if (brightnessKnown)
            showForActivity();
    }
    Timer {
        id: closeTimer
        interval: 900
        onTriggered: ShellState.sideMenuOpen = false
    }
    Timer {
        id: pollTimer
        interval: 700
        running: true
        repeat: true
        onTriggered: if (!readBrightness.running) readBrightness.running = true
    }
    Process {
        id: readBrightness
        command: ["brightnessctl", "-m"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.trim().split("\n").pop() || "";
                const match = line.match(/,(\d+)%/);
                if (match) {
                    side.brightness = Number(match[1]);
                    side.brightnessKnown = true;
                }
            }
        }
    }

    PanelWindow {
        id: edge
        screen: side.screen
        anchors { right: true; top: true; bottom: true }
        implicitWidth: 3
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "folio"
        WlrLayershell.layer: WlrLayer.Overlay
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: {
                ShellState.sideMenuOpen = true;
                closeTimer.stop();
            }
        }
    }

    PanelWindow {
        id: panel
        screen: side.screen
        anchors { right: true; top: true }
        margins.top: ((side.screen ? side.screen.height : 640) - implicitHeight) / 2
        implicitWidth: 150 * side.u
        implicitHeight: Math.min(320 * side.u, (side.screen ? side.screen.height : 640) * 0.5)
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        visible: ShellState.sideMenuOpen
        mask: visible ? null : nothing
        Region { id: nothing }
        WlrLayershell.namespace: "folio"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Rectangle {
            anchors.fill: parent
            color: Theme.bg
            border.width: 1
            border.color: Theme.faint
            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onEntered: closeTimer.stop()
                onExited: closeTimer.restart()
            }
            Row {
                anchors.centerIn: parent
                spacing: 20 * side.u
                Slider {
                    id: brightnessSlider
                    orientation: Qt.Vertical
                    width: 38 * side.u
                    height: panel.height - 56 * side.u
                    from: 0
                    to: 100
                    value: side.brightness
                    onMoved: side.setBrightness(value)
                    background: Item {
                        x: brightnessSlider.leftPadding + brightnessSlider.availableWidth / 2 - width / 2
                        y: brightnessSlider.topPadding
                        width: 4 * side.u
                        height: brightnessSlider.availableHeight
                        Rectangle { anchors.fill: parent; color: Theme.faint }
                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: parent.height * brightnessSlider.position
                            color: Theme.fg
                        }
                    }
                    handle: Item {
                        implicitWidth: 38 * side.u
                        implicitHeight: 38 * side.u
                        x: brightnessSlider.leftPadding + (brightnessSlider.availableWidth - width) / 2
                        y: brightnessSlider.topPadding + brightnessSlider.visualPosition * (brightnessSlider.availableHeight - height)
                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: Theme.bg
                            border.width: 1
                            border.color: Theme.faint
                        }
                        IconImage {
                            anchors.fill: parent
                            anchors.margins: 7 * side.u
                            source: Quickshell.hasThemeIcon("display-brightness-symbolic") ? Quickshell.iconPath("display-brightness-symbolic") : ""
                            visible: source.toString().length > 0
                        }
                        Text {
                            anchors.fill: parent
                            visible: !Quickshell.hasThemeIcon("display-brightness-symbolic")
                            text: "☼"
                            color: Theme.fg
                            font.pixelSize: 28 * side.u
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
                Slider {
                    id: volumeSlider
                    orientation: Qt.Vertical
                    width: 38 * side.u
                    height: panel.height - 56 * side.u
                    from: 0
                    to: 1
                    value: side.audio ? Math.min(1, side.audio.volume) : 0
                    onMoved: if (side.audio) side.audio.volume = value
                    background: Item {
                        x: volumeSlider.leftPadding + volumeSlider.availableWidth / 2 - width / 2
                        y: volumeSlider.topPadding
                        width: 4 * side.u
                        height: volumeSlider.availableHeight
                        Rectangle { anchors.fill: parent; color: Theme.faint }
                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: parent.height * volumeSlider.position
                            color: Theme.fg
                        }
                    }
                    handle: Item {
                        implicitWidth: 38 * side.u
                        implicitHeight: 38 * side.u
                        x: volumeSlider.leftPadding + (volumeSlider.availableWidth - width) / 2
                        y: volumeSlider.topPadding + volumeSlider.visualPosition * (volumeSlider.availableHeight - height)
                        Rectangle {
                            anchors.fill: parent
                            radius: width / 2
                            color: Theme.bg
                            border.width: 1
                            border.color: Theme.faint
                        }
                        IconImage {
                            anchors.fill: parent
                            anchors.margins: 7 * side.u
                            source: Quickshell.hasThemeIcon("audio-volume-high-symbolic") ? Quickshell.iconPath("audio-volume-high-symbolic") : ""
                            visible: source.toString().length > 0
                        }
                        Text {
                            anchors.fill: parent
                            visible: !Quickshell.hasThemeIcon("audio-volume-high-symbolic")
                            text: "◖))"
                            color: Theme.fg
                            font.pixelSize: 21 * side.u
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }
    }
}

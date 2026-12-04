pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import QtQuick.Window
import Quickshell.Services.Greetd
import "../utils"

Window {
    id: surface
    visible: true
    visibility: Window.FullScreen
    flags: Qt.FramelessWindowHint
    readonly property real u: Math.max(0.65, Theme.unit(screen))
    readonly property bool primarySurface: true
    readonly property bool compact: width < 760 || height < 620
    readonly property string sessionName: "Hyprland"
    readonly property var sessionCommand: ["sh", "-c", "/usr/bin/start-hyprland >/dev/null 2>&1"]
    property string username: Quickshell.env("FOLIO_GREETD_USER") || ""
    property string password: ""
    property string prompt: ""
    property bool echoResponse: false
    property bool sessionStarting: false
    property real handoffProgress: 0
    property string status: Greetd.available ? "Enter your account to begin." : "Greetd is not connected."
    property bool statusError: !Greetd.available

    width: screen ? screen.width : 1280
    height: screen ? screen.height : 720
    color: Theme.bg

    function begin(): void {
        if (!Greetd.available) {
            status = "Start Folio from greetd to sign in.";
            statusError = true;
            return;
        }
        if (username.trim().length === 0) {
            status = "Enter a user name first.";
            statusError = true;
            account.forceActiveFocus();
            return;
        }
        status = "Starting a session…";
        statusError = false;
        Greetd.createSession(username.trim());
    }
    function beginSessionTransition(): void {
        if (sessionStarting)
            return;
        sessionStarting = true;
        status = "Preparing your desktop…";
        statusError = false;
        handoffAnimation.restart();
    }
    function launchSession(): void {
        status = "Opening " + sessionName + "…";
        statusError = false;
        Greetd.launch(sessionCommand);
    }
    function submit(): void {
        if (!Greetd.available) {
            status = "Start Folio from greetd to sign in.";
            statusError = true;
            return;
        }
        if (Greetd.state === GreetdState.Inactive) {
            begin();
        } else if (Greetd.state === GreetdState.Authenticating) {
            if (password.length === 0) {
                passwordField.forceActiveFocus();
                return;
            }
            status = "Checking your details…";
            statusError = false;
            Greetd.respond(password);
            password = "";
            echoResponse = false;
        } else if (Greetd.state === GreetdState.ReadyToLaunch) {
            beginSessionTransition();
        }
    }
    function runSystemAction(action: string): void {
        Quickshell.execDetached(["systemctl", action]);
    }

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("../page.png")
        fillMode: Image.PreserveAspectCrop
        smooth: false
        visible: GraphicsInfo.api === GraphicsInfo.Software
    }

    ShaderEffect {
        id: weather
        property real time: 0
        property real clock: 0
        property real light: 0.58
        property real gale: surface.sessionStarting ? 1 : 0
        property real reach: cursorArea.containsMouse ? 1 : 0
        property real stir: 0
        property real pointerX: cursorArea.mouseX / Math.max(1, surface.width) * size.width
        property real pointerY: cursorArea.mouseY / Math.max(1, surface.height) * size.height
        property point pointer: Qt.point(pointerX, pointerY)
        property size size: Qt.size(640, 360)
        property color ink: Theme.fg
        property color paper: Theme.bg
        anchors.fill: parent
        visible: GraphicsInfo.api !== GraphicsInfo.Software
        fragmentShader: Qt.resolvedUrl("../shaders/Picture.frag.qsb")
        Behavior on gale {
            NumberAnimation {
                duration: 2200
                easing.type: Easing.InOutSine
            }
        }
        Behavior on reach {
            NumberAnimation {
                duration: 500
                easing.type: Easing.OutCubic
            }
        }
        Behavior on pointerX {
            SmoothedAnimation { velocity: 520 }
        }
        Behavior on pointerY {
            SmoothedAnimation { velocity: 520 }
        }
        NumberAnimation {
            id: settle
            target: weather
            property: "stir"
            from: 1
            to: 0
            duration: 1600
            easing.type: Easing.OutQuad
        }
        Timer {
            interval: 80
            running: weather.visible
            repeat: true
            onTriggered: {
                weather.time += 0.08;
                weather.clock += 0.08;
            }
        }
    }

    MouseArea {
        id: cursorArea
        anchors.fill: parent
        hoverEnabled: true
        enabled: surface.primarySurface
        onPositionChanged: settle.restart()
    }

    Rectangle {
        id: card
        anchors.centerIn: parent
        width: Math.min(1100 * surface.u, parent.width - 48 * surface.u)
        height: Math.min(580 * surface.u, parent.height - 48 * surface.u)
        color: Qt.alpha(Theme.bg, 0.9)
        opacity: 1 - surface.handoffProgress
        scale: 1 - surface.handoffProgress * 0.035
        enabled: !surface.sessionStarting
        border.width: 1
        border.color: Theme.faint

        Item {
            id: content
            anchors.fill: parent
            anchors.margins: 36 * surface.u

            Column {
                id: form
                anchors.centerIn: parent
                width: Math.min(780 * surface.u, content.width)
                spacing: 12 * surface.u

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatDateTime(clock.date, "HH:mm")
                    color: Theme.fg
                    font { family: Theme.serif; pixelSize: 82 * surface.u }
                }
                Small {
                    anchors.horizontalCenter: parent.horizontalCenter
                    screen: surface.screen
                    lit: false
                    text: Qt.formatDateTime(clock.date, "dddd  ·  MMMM d")
                }
                Item { width: 1; height: 14 * surface.u }
                Small {
                    screen: surface.screen
                    lit: false
                    text: "[ USER NAME ]"
                }
                Rectangle {
                    width: form.width
                    height: 56 * surface.u
                    color: Qt.alpha(Theme.fg, account.activeFocus ? 0.055 : 0.025)
                    border.width: 1
                    border.color: account.activeFocus ? Theme.dim : Theme.faint
                    TextInput {
                        id: account
                        anchors.fill: parent
                        anchors.leftMargin: 16 * surface.u
                        anchors.rightMargin: 16 * surface.u
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.fg
                        selectionColor: Theme.fg
                        selectedTextColor: Theme.bg
                        font {
                            family: Theme.serif
                            pixelSize: 24 * surface.u
                        }
                        text: surface.username
                        enabled: Greetd.state === GreetdState.Inactive
                        selectByMouse: true
                        onTextEdited: {
                            surface.username = text;
                            surface.statusError = false;
                        }
                        onAccepted: {
                            if (Greetd.state === GreetdState.Inactive)
                                surface.begin();
                            else
                                passwordField.forceActiveFocus();
                        }
                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            text: "User name"
                            color: Theme.dim
                            font: account.font
                            visible: account.text.length === 0 && !account.activeFocus
                        }
                    }
                }

                Small {
                    screen: surface.screen
                    lit: false
                    text: "[ " + (Greetd.state === GreetdState.Authenticating && surface.prompt.length > 0 ? surface.prompt.toUpperCase() : "PASSWORD") + " ]"
                }
                Row {
                    width: form.width
                    spacing: 8 * surface.u
                    Rectangle {
                        width: form.width * 0.70
                        height: 56 * surface.u
                        color: Qt.alpha(Theme.fg, passwordField.activeFocus ? 0.055 : 0.025)
                        border.width: 1
                        border.color: passwordField.activeFocus ? Theme.dim : Theme.faint
                        TextInput {
                        id: passwordField
                        anchors.fill: parent
                        anchors.leftMargin: 16 * surface.u
                        anchors.rightMargin: 16 * surface.u
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.fg
                        selectionColor: Theme.fg
                        selectedTextColor: Theme.bg
                        font {
                            family: Theme.serif
                            pixelSize: 24 * surface.u
                        }
                        text: surface.password
                        echoMode: surface.echoResponse ? TextInput.Normal : TextInput.Password
                        enabled: Greetd.state === GreetdState.Inactive || Greetd.state === GreetdState.Authenticating
                        selectByMouse: true
                        onTextEdited: {
                            surface.password = text;
                            surface.statusError = false;
                        }
                        onAccepted: surface.submit()
                        Keys.onPressed: event => {
                            if (event.key === Qt.Key_Escape) {
                                surface.password = "";
                                if (Greetd.state === GreetdState.Authenticating) {
                                    Greetd.cancelSession();
                                    surface.status = "Sign-in cancelled.";
                                }
                                event.accepted = true;
                            }
                        }
                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            text: "Enter your password"
                            color: Theme.dim
                            font: passwordField.font
                            visible: passwordField.text.length === 0 && !passwordField.activeFocus
                        }
                        }
                    }
                    Rectangle {
                        id: continueButton
                        width: form.width * 0.30 - 8 * surface.u
                        height: 56 * surface.u
                        color: buttonMouse.containsMouse ? Theme.fg : Qt.alpha(Theme.fg, 0.10)
                        border.width: 1
                        border.color: buttonMouse.containsMouse ? Theme.fg : Theme.faint
                        Behavior on color { ColorAnimation { duration: 140 } }
                        Text {
                            anchors.centerIn: parent
                            text: Greetd.state === GreetdState.Authenticating ? "[ Unlock ↵ ]" : "[ Continue ↵ ]"
                            color: buttonMouse.containsMouse ? Theme.bg : Theme.fg
                            font { family: Theme.mono; pixelSize: 14 * surface.u }
                        }
                        MouseArea {
                            id: buttonMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: surface.primarySurface
                            cursorShape: Qt.PointingHandCursor
                            onClicked: surface.submit()
                        }
                    }
                }

                Text {
                    width: form.width
                    height: 22 * surface.u
                    text: surface.status
                    color: surface.statusError ? Theme.signal : Theme.dim
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                    font {
                        family: Theme.serif
                        pixelSize: 16 * surface.u
                        italic: true
                    }
                }

                Row {
                    width: form.width
                    spacing: 20 * surface.u
                    Small {
                        screen: surface.screen
                        lit: false
                        link: true
                        text: "[ REBOOT ]"
                        onPressed: surface.runSystemAction("reboot")
                    }
                    Small {
                        screen: surface.screen
                        lit: false
                        link: true
                        text: "[ SHUT DOWN ]"
                        onPressed: surface.runSystemAction("poweroff")
                    }
                }
            }
        }
    }

    Rectangle {
        id: handoffOverlay
        anchors.fill: parent
        z: 10
        color: Theme.bg
        opacity: surface.handoffProgress
        visible: surface.sessionStarting

        Column {
            anchors.centerIn: parent
            width: Math.min(parent.width * 0.6, 420 * surface.u)
            spacing: 18 * surface.u
            opacity: Math.min(1, surface.handoffProgress * 2)

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "ENTERING SESSION"
                color: Theme.fg
                font { family: Theme.mono; pixelSize: 14 * surface.u; letterSpacing: 2 * surface.u }
            }
            Rectangle {
                width: parent.width * surface.handoffProgress
                height: 1 * surface.u
                anchors.horizontalCenter: parent.horizontalCenter
                color: Theme.fg
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "Preparing " + surface.sessionName
                color: Theme.dim
                font { family: Theme.serif; pixelSize: 18 * surface.u; italic: true }
            }
        }

        NumberAnimation {
            id: handoffAnimation
            target: surface
            property: "handoffProgress"
            from: 0
            to: 1
            duration: 1500
            easing.type: Easing.InOutCubic
            onFinished: blackFade.start()
        }
    }

    Rectangle {
        id: blackOverlay
        anchors.fill: parent
        z: 11
        color: "black"
        opacity: 0
        visible: opacity > 0

        NumberAnimation {
            id: blackFade
            target: blackOverlay
            property: "opacity"
            to: 1
            duration: 700
            easing.type: Easing.InOutQuad
            onFinished: surface.launchSession()
        }
    }

    Connections {
        target: Greetd
        enabled: surface.primarySurface
        function onAuthMessage(message, error, responseRequired, echoResponse) {
            surface.status = message.length > 0 ? message : "Authentication required."
            surface.statusError = error
            if (responseRequired) {
                surface.prompt = message
                surface.echoResponse = echoResponse
                passwordField.forceActiveFocus()
            }
        }
        function onAuthFailure(message) {
            handoffAnimation.stop()
            surface.sessionStarting = false
            surface.handoffProgress = 0
            surface.password = ""
            surface.prompt = ""
            surface.status = message.length > 0 ? message : "That was not accepted. Try again."
            surface.statusError = true
            Greetd.cancelSession()
        }
        function onReadyToLaunch() {
            surface.password = ""
            surface.prompt = ""
            surface.beginSessionTransition()
        }
        function onError(message) {
            handoffAnimation.stop()
            surface.sessionStarting = false
            surface.handoffProgress = 0
            surface.status = message
            surface.statusError = true
        }
        function onLaunched() {
            surface.status = "Session started."
            surface.statusError = false
        }
    }

    Component.onCompleted: {
        if (!primarySurface)
            return;
        if (username.trim().length > 0) {
            passwordField.forceActiveFocus();
            if (Greetd.available)
                begin();
        } else if (Greetd.available) {
            account.forceActiveFocus();
        }
    }
}

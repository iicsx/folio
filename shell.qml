import QtQuick
import Quickshell
import "views"
import "widgets"
import "utils"

ShellRoot {
    Variants {
        model: Quickshell.screens
        Page {
            required property var modelData
            screen: modelData
        }
    }
    Variants {
        model: Quickshell.screens
        TopLine {
            required property var modelData
            screen: modelData
        }
    }
    Variants {
        model: Quickshell.screens
        BottomLine {
            required property var modelData
            screen: modelData
        }
    }
    Ask {}
    TrayMenu {}
    KeySheet {}
    Session {}
    SideMenu {}
    Lock {}
}

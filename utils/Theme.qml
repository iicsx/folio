pragma Singleton
import QtQuick

QtObject {
    readonly property var colors: Config.values.colors || ({})
    readonly property color bg: colors.bg || "#1b1b1b"
    readonly property color fg: colors.fg || "#e6e1d5"
    readonly property color bg_alt: colors.bg_alt || "#0a0a0b"
    readonly property color accent: colors.accent || "#e6e1d5"
    readonly property color dim: colors.dim || "#8b877d"
    readonly property color faint: colors.faint || "#343330"
    readonly property color surface_alt: colors.surface_alt || "#343330"
    readonly property color surface: colors.surface || "#1c1b1a"
    readonly property color cyan: colors.cyan || "#bdb8ac"
    readonly property color blue: colors.blue || "#a39f95"
    readonly property color green: colors.green || "#c9c4b8"
    readonly property color magenta: colors.magenta || "#b7b2a6"
    readonly property color red: colors.red || "#ff4a2b"
    readonly property color yellow: colors.yellow || "#d9d4c7"
    readonly property color signal: red
    readonly property string mono: "Departure Mono"
    readonly property string serif: "Newsreader"

    function unit(screen): real {
        return screen ? Math.min(1, screen.height / 1440) : 1;
    }
    function small(screen): int {
        return !screen || screen.height >= 1300 ? 30 : 15;
    }

}

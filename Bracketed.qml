import QtQuick

Small {
    property string label: ""
    property string outsidePrefix: ""
    text: label.length > 0 ? outsidePrefix + "[ " + label + " ]" : ""
}

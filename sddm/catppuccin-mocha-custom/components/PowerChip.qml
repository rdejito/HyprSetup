import QtQuick 2.0

Rectangle {
    id: chip

    property string label: ""
    property string glyph: ""
    property color accent: "#CBA6F7"
    property real scaleFactor: 1
    property bool hovered: mouse.containsMouse
    property bool pressed: mouse.pressed

    signal clicked()

    width: Math.max(112 * scaleFactor, labelRow.implicitWidth + 28 * scaleFactor)
    height: 40 * scaleFactor
    radius: height / 2
    color: pressed ? Qt.rgba(accent.r, accent.g, accent.b, 0.22)
         : hovered ? Qt.rgba(accent.r, accent.g, accent.b, 0.14)
         : "#99181825"
    border.color: hovered ? Qt.rgba(accent.r, accent.g, accent.b, 0.75) : "#44CBA6F7"
    border.width: 1

    Behavior on color { ColorAnimation { duration: 140 } }
    Behavior on border.color { ColorAnimation { duration: 140 } }

    Row {
        id: labelRow
        anchors.centerIn: parent
        spacing: 8 * scaleFactor

        Text {
            visible: chip.glyph !== ""
            text: chip.glyph
            color: chip.accent
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 12 * scaleFactor
            font.bold: true
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            text: chip.label
            color: chip.accent
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 11 * scaleFactor
            font.bold: true
            font.letterSpacing: 0.6
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: chip.clicked()
    }
}

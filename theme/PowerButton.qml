// Round power button with its name below, as at the bottom of the macOS login.
import QtQuick

Column {
    id: button

    property string icon: ""
    property string text: ""
    property color fg: "white"
    property string fontFamily: ""
    property string iconFamily: ""
    signal clicked

    spacing: 8

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 44
        height: 44
        radius: 22
        color: area.containsMouse ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(1, 1, 1, 0.16)
        Behavior on color { ColorAnimation { duration: 120 } }

        Text {
            anchors.centerIn: parent
            text: button.icon
            color: button.fg
            font.family: button.iconFamily
            font.pixelSize: 18
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: button.text
        color: button.fg
        opacity: 0.85
        font.family: button.fontFamily
        font.pixelSize: 12
    }
}

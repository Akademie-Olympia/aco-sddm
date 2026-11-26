// A quiet text button, for example "Anderer Benutzer".
import QtQuick

Text {
    id: link

    property color fg: "white"
    property string fontFamily: ""
    signal clicked

    color: fg
    opacity: area.containsMouse ? 1 : 0.75
    font.family: fontFamily
    font.pixelSize: 14

    MouseArea {
        id: area
        anchors.fill: parent
        anchors.margins: -6
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: link.clicked()
    }
}

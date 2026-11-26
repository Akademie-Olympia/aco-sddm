// Round user picture; without a picture of its own, the user's initial.
import QtQuick
import QtQuick.Effects

Item {
    id: avatar

    property int size: 96
    property string source: ""
    property string label: ""
    property color fg: "white"
    // SDDM hands out its generic face when a user has none; show the initial instead.
    readonly property bool hasPicture: source !== "" && source.indexOf("/sddm/faces/.face.icon") < 0
                                       && picture.status === Image.Ready

    width: size
    height: size

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: Qt.rgba(1, 1, 1, 0.18)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.3)

        Text {
            anchors.centerIn: parent
            visible: !avatar.hasPicture
            text: avatar.label.length > 0 ? avatar.label.charAt(0).toUpperCase() : ""
            color: avatar.fg
            font.pixelSize: Math.round(avatar.size * 0.42)
            font.weight: Font.DemiBold
        }
    }

    Image {
        id: picture
        anchors.fill: parent
        source: avatar.source
        sourceSize: Qt.size(avatar.size * 2, avatar.size * 2)
        fillMode: Image.PreserveAspectCrop
        visible: false
        layer.enabled: true
    }

    Rectangle {
        id: mask
        anchors.fill: parent
        radius: width / 2
        visible: false
        layer.enabled: true
    }

    MultiEffect {
        anchors.fill: parent
        source: picture
        maskEnabled: true
        maskSource: mask
        visible: avatar.hasPicture
    }
}

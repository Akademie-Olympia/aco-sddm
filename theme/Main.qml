// ============================================================================
// ACO login screen for SDDM (Qt 6), in the spirit of macOS.
//
// Two states:
//   idle   the wallpaper with the date and a large clock; any key or click wakes it
//   login  the wallpaper blurred and dimmed, the round picture and name of the last
//          user, a password field, "switch user" when there are several users, and
//          sleep / restart / power off at the bottom
// After a minute without input the screen falls back to idle.
//
// Colours, fonts and rounding come from theme.conf, which `aco-login theme` renders
// from aco-theme (see ../aco-theme/theme.conf.tpl). Text is always light, as on the
// lock screen. SDDM provides: sddm (login, power), userModel, sessionModel, config.
// ============================================================================
import QtQuick
import QtQuick.Effects

Rectangle {
    id: root

    property bool awake: false
    property bool choosingUser: false
    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    readonly property color fg: config.fg
    readonly property color accent: config.accent
    readonly property string uiFont: config.font
    readonly property string iconFont: config.iconFont
    readonly property int radius: Number(config.radius)

    width: 1920
    height: 1080
    color: config.bg

    function wake() {
        if (!awake) {
            awake = true
            password.forceActiveFocus()
        }
        idle.restart()
    }

    function sleep() {
        awake = false
        choosingUser = false
        password.text = ""
        message.text = ""
        root.forceActiveFocus()
    }

    function login() {
        if (users.currentItem)
            sddm.login(users.currentItem.userName, password.text, root.sessionIndex)
    }

    // Users and sessions as invisible lists, so the current entry's data is at hand.
    // They need a size, or ListView would create no entries at all.
    ListView {
        id: users
        width: 1
        height: 1
        opacity: 0
        enabled: false
        model: userModel
        currentIndex: root.userIndex
        delegate: Item {
            width: 1
            height: 1
            required property string name
            required property string realName
            required property string icon
            readonly property string userName: name
            readonly property string displayName: realName !== "" ? realName : name
            readonly property string avatar: icon
        }
    }

    ListView {
        id: sessions
        width: 1
        height: 1
        opacity: 0
        enabled: false
        model: sessionModel
        currentIndex: root.sessionIndex
        delegate: Item {
            width: 1
            height: 1
            required property string name
            readonly property string sessionName: name
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            password.text = ""
            message.text = "Falsches Passwort"
            shake.restart()
            password.forceActiveFocus()
        }
    }

    // --- Background -----------------------------------------------------------
    Image {
        id: wallpaper
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: wallpaper
        autoPaddingEnabled: false
        blurEnabled: true
        blurMax: 64
        blur: root.awake ? 1.0 : 0.0
        brightness: root.awake ? -0.18 : -0.08
        Behavior on blur { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }
        Behavior on brightness { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }
    }

    // --- Date and clock ---------------------------------------------------------
    Column {
        id: clock
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.awake ? root.height * 0.07 : root.height * 0.11
        spacing: 0
        Behavior on y { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }

        Text {
            id: date
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.fg
            opacity: 0.85
            font.family: root.uiFont
            font.pixelSize: Math.round(root.height * 0.026)
            font.weight: Font.Medium
        }

        Text {
            id: time
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.fg
            font.family: root.uiFont
            font.pixelSize: root.awake ? Math.round(root.height * 0.09) : Math.round(root.height * 0.14)
            font.weight: Font.DemiBold
            Behavior on font.pixelSize { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }
        }

        Timer {
            interval: 1000
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: {
                const now = new Date()
                date.text = now.toLocaleDateString(Qt.locale(), "dddd, d. MMMM")
                time.text = now.toLocaleTimeString(Qt.locale(), config.clockFormat || "HH:mm")
            }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.height * 0.06
        text: "Zum Anmelden eine Taste drücken"
        color: root.fg
        opacity: root.awake ? 0 : 0.7
        font.family: root.uiFont
        font.pixelSize: 15
        Behavior on opacity { NumberAnimation { duration: 250 } }
    }

    // --- Login: picture, name, password -----------------------------------------
    Column {
        id: panel
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height * 0.52
        spacing: 14
        opacity: root.awake && !root.choosingUser ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 300 } }

        Avatar {
            anchors.horizontalCenter: parent.horizontalCenter
            size: 104
            source: users.currentItem ? users.currentItem.avatar : ""
            label: users.currentItem ? users.currentItem.displayName : ""
            fg: root.fg
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: users.currentItem ? users.currentItem.displayName : ""
            color: root.fg
            font.family: root.uiFont
            font.pixelSize: 20
            font.weight: Font.DemiBold
        }

        Rectangle {
            id: field
            anchors.horizontalCenter: parent.horizontalCenter
            width: 260
            height: 36
            radius: height / 2
            color: Qt.rgba(1, 1, 1, 0.16)
            border.width: 1
            border.color: password.activeFocus ? Qt.rgba(1, 1, 1, 0.45) : Qt.rgba(1, 1, 1, 0.25)

            TextInput {
                id: password
                anchors.fill: parent
                anchors.leftMargin: 18
                anchors.rightMargin: 40
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                passwordCharacter: "●"
                color: root.fg
                font.family: root.uiFont
                font.pixelSize: 14
                selectionColor: root.accent
                clip: true
                onTextChanged: { message.text = ""; idle.restart() }
                onAccepted: root.login()
                Keys.onEscapePressed: root.sleep()

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Passwort eingeben"
                    color: root.fg
                    opacity: 0.6
                    visible: password.text === ""
                    font: password.font
                }
            }

            // Arrow that logs in, like the button in the macOS field.
            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 5
                anchors.verticalCenter: parent.verticalCenter
                width: 26
                height: 26
                radius: 13
                color: password.text === "" ? Qt.rgba(1, 1, 1, 0.18) : root.accent
                Text {
                    anchors.centerIn: parent
                    text: ""
                    color: root.fg
                    font.family: root.iconFont
                    font.pixelSize: 13
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.login() }
            }

            SequentialAnimation {
                id: shake
                loops: 2
                NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: -12; duration: 50 }
                NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 12; duration: 100 }
                NumberAnimation { target: field; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
            }
        }

        Text {
            id: message
            anchors.horizontalCenter: parent.horizontalCenter
            color: config.red
            font.family: root.uiFont
            font.pixelSize: 13
            height: 16
        }

        LinkButton {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: userModel.count > 1
            text: "Anderer Benutzer"
            fg: root.fg
            fontFamily: root.uiFont
            onClicked: root.choosingUser = true
        }
    }

    // --- Switch user: every user as a round picture ------------------------------
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height * 0.5
        spacing: 36
        opacity: root.choosingUser ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 300 } }

        Repeater {
            model: userModel
            delegate: Column {
                id: entry
                required property int index
                required property string name
                required property string realName
                required property string icon
                spacing: 10

                Avatar {
                    anchors.horizontalCenter: parent.horizontalCenter
                    size: 84
                    source: entry.icon
                    label: entry.realName !== "" ? entry.realName : entry.name
                    fg: root.fg
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.userIndex = entry.index
                            root.choosingUser = false
                            password.text = ""
                            password.forceActiveFocus()
                        }
                    }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: entry.realName !== "" ? entry.realName : entry.name
                    color: root.fg
                    font.family: root.uiFont
                    font.pixelSize: 15
                }
            }
        }
    }

    // --- Session (only when there is a choice) and power -------------------------
    LinkButton {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 28
        visible: root.awake && sessionModel.count > 1
        text: "   " + (sessions.currentItem ? sessions.currentItem.sessionName : "")
        fg: root.fg
        fontFamily: root.uiFont
        onClicked: root.sessionIndex = (root.sessionIndex + 1) % sessionModel.count
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.height * 0.05
        spacing: 40
        opacity: root.awake ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 300 } }

        PowerButton { visible: sddm.canSuspend; icon: "󰒲"; text: "Ruhezustand"; fg: root.fg; fontFamily: root.uiFont; iconFamily: root.iconFont; onClicked: sddm.suspend() }
        PowerButton { visible: sddm.canReboot; icon: "󰜉"; text: "Neustart"; fg: root.fg; fontFamily: root.uiFont; iconFamily: root.iconFont; onClicked: sddm.reboot() }
        PowerButton { visible: sddm.canPowerOff; icon: "󰐥"; text: "Ausschalten"; fg: root.fg; fontFamily: root.uiFont; iconFamily: root.iconFont; onClicked: sddm.powerOff() }
    }

    // --- Input: any key or click wakes the screen; idle puts it back to sleep ------
    Timer {
        id: idle
        interval: 60000
        onTriggered: if (password.text === "") root.sleep()
    }

    MouseArea {
        anchors.fill: parent
        z: -1
        onClicked: root.wake()
    }

    focus: true
    Keys.onPressed: function (event) {
        if (root.awake)
            return
        root.wake()
        // A typed character already belongs to the password.
        if (event.text.length === 1 && event.text >= " ")
            password.text = event.text
        event.accepted = true
    }

    Component.onCompleted: root.forceActiveFocus()
}

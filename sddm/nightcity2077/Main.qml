import QtQuick

Rectangle {
    id: root
    width: 1366; height: 768
    color: "#08080c"
    readonly property color cY: "#fcee0a"
    readonly property color cR: "#ff6056"
    readonly property color cC: "#5ef6ff"
    readonly property color cBg: "#08080c"
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0

    FontLoader { id: fBold; source: "fonts/Rajdhani-Bold.ttf" }
    FontLoader { id: fMed;  source: "fonts/Rajdhani-Medium.ttf" }
    FontLoader { id: fMono; source: "fonts/ShareTechMono-Regular.ttf" }

    Connections {
        target: sddm
        function onLoginSucceeded() { status.text = "> ACCESS GRANTED"; status.color = root.cC }
        function onLoginFailed() {
            status.text = "> ACCESS DENIED :: INVALID CREDENTIALS"; status.color = root.cR
            pass.text = ""; pass.forceActiveFocus(); shake.start()
        }
    }

    Image { anchors.fill: parent; source: config.background; fillMode: Image.PreserveAspectCrop; opacity: 0.35 }
    // scanlines
    Column { anchors.fill: parent; Repeater { model: root.height / 4
        Rectangle { width: root.width; height: 4; color: "transparent"
            Rectangle { width: parent.width; height: 1; color: "#000000"; opacity: 0.5 } } } }

    // clock top-right
    Column {
        anchors { top: parent.top; left: parent.left; margins: 70 }
        Text { id: clk; color: root.cY; font.family: fBold.name; font.weight: Font.Bold; font.pixelSize: 64
            text: Qt.formatTime(new Date(), "HH:mm") }
        Text { id: dt; color: root.cR; font.family: fMono.name; font.pixelSize: 18
            text: Qt.formatDate(new Date(), "yyyy.MM.dd // dddd").toUpperCase() }
        Timer { interval: 1000; running: true; repeat: true
            onTriggered: { clk.text = Qt.formatTime(new Date(), "HH:mm"); dt.text = Qt.formatDate(new Date(), "yyyy.MM.dd // dddd").toUpperCase() } }
    }

    // login panel
    Item {
        id: panel
        width: 560; height: 380
        anchors.centerIn: parent
        SequentialAnimation { id: shake
            NumberAnimation { target: panel; property: "anchors.horizontalCenterOffset"; to: -14; duration: 40 }
            NumberAnimation { target: panel; property: "anchors.horizontalCenterOffset"; to: 14; duration: 40 }
            NumberAnimation { target: panel; property: "anchors.horizontalCenterOffset"; to: -8; duration: 40 }
            NumberAnimation { target: panel; property: "anchors.horizontalCenterOffset"; to: 0; duration: 40 } }

        Rectangle { anchors.fill: parent; color: root.cBg; opacity: 0.92; border.color: root.cR; border.width: 2 }
        // yellow header bar
        Rectangle { id: hdr; x: 0; y: 0; width: parent.width; height: 64; color: root.cY
            Text { anchors { left: parent.left; leftMargin: 20; verticalCenter: parent.verticalCenter }
                text: "RD-OS // AUTHENTICATION"; color: root.cBg; font.family: fBold.name; font.weight: Font.Bold; font.pixelSize: 32 }
            Row { anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                spacing: 6
                Repeater { model: 5; Rectangle { width: 8; height: 26; color: root.cBg } } }
        }
        // corner cut
        Rectangle { width: 40; height: 40; rotation: 45; color: root.color; x: parent.width - 20; y: parent.height - 20 }

        Column {
            anchors { top: hdr.bottom; left: parent.left; right: parent.right; margins: 28 }
            spacing: 10

            Text { text: "USER_ID"; color: root.cC; font.family: fMono.name; font.pixelSize: 16 }
            Rectangle { width: parent.width; height: 44; color: "#120f16"; border.color: user.activeFocus ? root.cC : root.cR; border.width: 1
                TextInput { id: user; anchors.fill: parent; anchors.margins: 10; verticalAlignment: TextInput.AlignVCenter
                    color: root.cR; font.family: fMono.name; font.pixelSize: 20; selectionColor: root.cC
                    text: userModel.lastUser; KeyNavigation.tab: pass
                    onAccepted: pass.forceActiveFocus() } }

            Text { text: "PASSKEY"; color: root.cC; font.family: fMono.name; font.pixelSize: 16 }
            Rectangle { width: parent.width; height: 44; color: "#120f16"; border.color: pass.activeFocus ? root.cC : root.cR; border.width: 1
                TextInput { id: pass; anchors.fill: parent; anchors.margins: 10; verticalAlignment: TextInput.AlignVCenter
                    color: root.cR; font.family: fMono.name; font.pixelSize: 20; echoMode: TextInput.Password
                    passwordCharacter: "■"; focus: true; KeyNavigation.tab: user
                    onAccepted: doLogin() } }

            Item { width: 1; height: 6 }
            Row { spacing: 14
                Rectangle { id: btn; width: 200; height: 46; color: ma.containsMouse ? root.cC : root.cY
                    Text { anchors.centerIn: parent; text: "JACK IN"; color: root.cBg; font.family: fBold.name; font.weight: Font.Bold; font.pixelSize: 26 }
                    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; onClicked: doLogin() } }
                Rectangle { width: 300; height: 46; color: "transparent"; border.color: root.cC; border.width: 1
                    Text { anchors.centerIn: parent; width: parent.width - 16; elide: Text.ElideRight; horizontalAlignment: Text.AlignHCenter
                        color: root.cC; font.family: fMono.name; font.pixelSize: 16
                        text: "SESSION: " + (sessionList.currentItem ? sessionList.currentItem.sname : "") + "  ▸" }
                    MouseArea { anchors.fill: parent; onClicked: root.sessionIndex = (root.sessionIndex + 1) % sessionModel.rowCount() } }
            }
            Text { id: status; text: "> AWAITING INPUT_"; color: root.cR; font.family: fMono.name; font.pixelSize: 16 }
        }
    }

    // hidden list to read session names
    ListView { id: sessionList; model: sessionModel; currentIndex: root.sessionIndex; visible: false; width: 1; height: 1
        delegate: Item { property string sname: name } }

    // power buttons bottom-right
    Row {
        anchors { bottom: parent.bottom; right: parent.right; margins: 36 }
        spacing: 12
        Repeater {
            model: [ { t: "SUSPEND", a: 0, ok: sddm.canSuspend }, { t: "REBOOT", a: 1, ok: sddm.canReboot }, { t: "SHUTDOWN", a: 2, ok: sddm.canPowerOff } ]
            Rectangle { visible: modelData.ok; width: 130; height: 38; color: pm.containsMouse ? root.cR : "transparent"; border.color: root.cR; border.width: 1
                Text { anchors.centerIn: parent; text: modelData.t; color: pm.containsMouse ? root.cBg : root.cR; font.family: fBold.name; font.weight: Font.Bold; font.pixelSize: 20 }
                MouseArea { id: pm; anchors.fill: parent; hoverEnabled: true
                    onClicked: modelData.a === 0 ? sddm.suspend() : modelData.a === 1 ? sddm.reboot() : sddm.powerOff() } }
        }
    }

    function doLogin() { status.text = "> AUTHENTICATING..."; status.color = root.cY; sddm.login(user.text, pass.text, root.sessionIndex) }
    Component.onCompleted: { if (user.text === "") user.forceActiveFocus(); else pass.forceActiveFocus() }
}

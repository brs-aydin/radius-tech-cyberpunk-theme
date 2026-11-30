// RD-OS boot splash: KSplash sets `stage` from 1 to 6 while Plasma starts
import QtQuick

Rectangle {
    id: root
    color: "#08080c"
    property int stage: 0
    readonly property real s: Math.min(width / 1366, height / 768)
    readonly property color cY: "#fcee0a"
    readonly property color cC: "#5ef6ff"
    readonly property color cR: "#ff6056"
    readonly property color cDim: "#964844"

    FontLoader { id: fHead; source: "fonts/Rajdhani-Bold.ttf" }
    FontLoader { id: fMono; source: "fonts/ShareTechMono-Regular.ttf" }
    readonly property string head: fHead.status === FontLoader.Ready ? fHead.name : "Rajdhani"
    readonly property string mono: fMono.status === FontLoader.Ready ? fMono.name : "monospace"

    readonly property var steps: [
        "KERNEL LINK", "DISPLAY SERVER", "WINDOW MANAGER", "PLASMA SHELL", "HUD OVERLAY", "SESSION READY"
    ]

    Column {
        anchors.centerIn: parent
        spacing: 18 * root.s

        // yellow slab with cut corner
        Item {
            width: 560 * root.s; height: 130 * root.s
            Canvas {
                anchors.fill: parent
                onPaint: {
                    var g = getContext("2d"), c = 30 * root.s
                    g.fillStyle = root.cY
                    g.beginPath(); g.moveTo(0, 0); g.lineTo(width - c, 0); g.lineTo(width, c); g.lineTo(width, height); g.lineTo(0, height); g.closePath(); g.fill()
                }
            }
            Text { x: 24 * root.s; y: 6 * root.s; text: "RADIUS TECH"; color: "#08080c"; font.family: root.head; font.weight: Font.Bold; font.styleName: "Bold"; font.pixelSize: 78 * root.s }
            Text { x: 26 * root.s; y: 92 * root.s; text: "RD-OS // BOOT SEQUENCE"; color: "#08080c"; font.family: root.mono; font.pixelSize: 20 * root.s }
        }

        // segmented progress bar
        Row {
            spacing: 4 * root.s
            Repeater {
                model: 30
                Rectangle {
                    width: (560 * root.s - 29 * 4 * root.s) / 30; height: 14 * root.s
                    color: index < Math.round(root.stage / 6 * 30) ? root.cY : "#1e1a22"
                    Behavior on color { ColorAnimation { duration: 180 } }
                }
            }
        }

        // boot log
        Column {
            spacing: 4 * root.s
            Repeater {
                model: root.steps
                Text {
                    text: "> " + modelData + " " + ".".repeat(22 - modelData.length) + (index < root.stage ? " OK" : "")
                    color: index < root.stage ? (index === root.stage - 1 ? root.cY : root.cR) : "#3a2a30"
                    font.family: root.mono; font.pixelSize: 17 * root.s
                }
            }
        }
    }

    Text {
        anchors { bottom: parent.bottom; right: parent.right; margins: 28 * root.s }
        text: "// SYS.STATUS: " + (root.stage >= 6 ? "ONLINE" : "BOOTING")
        color: root.stage >= 6 ? root.cC : root.cDim
        font.family: root.mono; font.pixelSize: 16 * root.s
    }
}

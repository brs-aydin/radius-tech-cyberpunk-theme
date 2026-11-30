// Square title-bar button with a hand-drawn glyph
import QtQuick
import org.kde.kwin.decoration

DecorationButton {
    id: button
    property real size: 20
    width: size
    height: size
    readonly property bool isClose: buttonType == DecorationOptions.DecorationButtonClose
    readonly property bool active: decoration.client.active
    readonly property color glyph: hovered ? (isClose ? "#ffffff" : root.cYellow)
                                           : (active ? root.cVoid : root.cCoral)

    Rectangle {
        anchors.fill: parent
        color: button.isClose ? root.cAlert : root.cVoid
        opacity: button.pressed ? 0.75 : (button.hovered ? 1 : 0)
    }
    Canvas {
        id: glyphCanvas
        anchors.fill: parent
        anchors.margins: Math.round(button.size * 0.28)
        onPaint: {
            var g = getContext("2d"); g.reset()
            g.strokeStyle = button.glyph; g.fillStyle = button.glyph; g.lineWidth = 2
            var w = width, h = height
            switch (button.buttonType) {
            case DecorationOptions.DecorationButtonClose:
                g.beginPath(); g.moveTo(0, 0); g.lineTo(w, h); g.moveTo(w, 0); g.lineTo(0, h); g.stroke(); break
            case DecorationOptions.DecorationButtonMaximizeRestore:
                if (decoration.client.maximized) {
                    g.strokeRect(1, 4, w - 5, h - 5); g.beginPath(); g.moveTo(4, 1); g.lineTo(w - 1, 1); g.lineTo(w - 1, h - 4); g.stroke()
                } else {
                    g.strokeRect(1, 1, w - 2, h - 2); g.fillRect(1, 1, w - 2, 3)
                }
                break
            case DecorationOptions.DecorationButtonMinimize:
                g.fillRect(0, h - 3, w, 2.5); break
            case DecorationOptions.DecorationButtonOnAllDesktops:
                g.beginPath(); g.moveTo(w / 2, 0); g.lineTo(w, h / 2); g.lineTo(w / 2, h); g.lineTo(0, h / 2); g.closePath()
                if (decoration.client.onAllDesktops) g.fill(); else g.stroke(); break
            case DecorationOptions.DecorationButtonKeepAbove:
                g.beginPath(); g.moveTo(0, h * 0.75); g.lineTo(w / 2, h * 0.2); g.lineTo(w, h * 0.75); g.stroke(); break
            case DecorationOptions.DecorationButtonKeepBelow:
                g.beginPath(); g.moveTo(0, h * 0.25); g.lineTo(w / 2, h * 0.8); g.lineTo(w, h * 0.25); g.stroke(); break
            case DecorationOptions.DecorationButtonShade:
                g.fillRect(0, 1, w, 2.5); break
            case DecorationOptions.DecorationButtonQuickHelp:
                g.font = "bold " + Math.round(h) + "px sans-serif"; g.textAlign = "center"; g.textBaseline = "middle"; g.fillText("?", w / 2, h / 2); break
            default:
                g.fillRect(w * 0.3, h * 0.3, w * 0.4, h * 0.4)
            }
        }
    }
    onGlyphChanged: glyphCanvas.requestPaint()
    Connections {
        target: decoration.client
        function onMaximizedChanged() { glyphCanvas.requestPaint() }
        function onOnAllDesktopsChanged() { glyphCanvas.requestPaint() }
    }
}

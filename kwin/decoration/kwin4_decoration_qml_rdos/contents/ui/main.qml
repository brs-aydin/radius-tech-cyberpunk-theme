// RD-OS window decoration: flat, sharp, cut top-right corner
import QtQuick
import org.kde.kwin.decoration

Decoration {
    id: root
    alpha: true   // lets the cut corner be transparent

    readonly property color cVoid: "#08080c"
    readonly property color cPanel: "#141218"
    readonly property color cYellow: "#fcee0a"
    readonly property color cCoral: "#ff6056"
    readonly property color cAlert: "#ff003c"
    readonly property color cDim: "#3a2a30"

    readonly property bool active: decoration.client.active
    readonly property bool maximized: decoration.client.maximized
    readonly property int border: 2
    readonly property int titleHeight: 28
    readonly property int cut: maximized ? 0 : 18
    property int buttonSize: 20

    DecorationOptions { id: options; deco: decoration }

    // frame + title bar, painted as one polygon so the corner can be cut
    Canvas {
        id: frame
        anchors.fill: parent
        onPaint: {
            var g = getContext("2d"); g.reset()
            var w = width, h = height, t = root.titleHeight + (root.maximized ? 0 : root.border), c = root.cut
            // outer border (full window outline with cut corner)
            g.fillStyle = root.active ? root.cYellow : root.cDim
            g.beginPath(); g.moveTo(0, 0); g.lineTo(w - c, 0); g.lineTo(w, c); g.lineTo(w, h); g.lineTo(0, h); g.closePath(); g.fill()
            // title bar
            g.fillStyle = root.active ? root.cYellow : root.cPanel
            var b = root.maximized ? 0 : root.border
            g.beginPath(); g.moveTo(b, b); g.lineTo(w - c - b * 0.4, b); g.lineTo(w - b, c + b * 0.4); g.lineTo(w - b, t); g.lineTo(b, t); g.closePath(); g.fill()
            // thin accent line under the title bar
            g.fillStyle = root.active ? root.cVoid : root.cAlert
            g.fillRect(b, t - 1, w - 2 * b, 1)
            // HUD-style tick marks after the title, active only
            if (root.active) {
                g.fillStyle = root.cVoid
                for (var i = 0; i < 4; i++) g.fillRect(b + 6 + i * 5, t - 9, 3, 5)
            }
        }
        Connections {
            target: root
            function onActiveChanged() { frame.requestPaint() }
            function onMaximizedChanged() { frame.requestPaint() }
        }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    Item {
        id: titleRow
        anchors { left: parent.left; right: parent.right; top: parent.top
                  leftMargin: root.maximized ? 4 : 30; rightMargin: root.maximized ? 4 : root.cut + 4
                  topMargin: (root.maximized ? 0 : root.border) + (root.titleHeight - root.buttonSize) / 2 }
        height: root.buttonSize

        ButtonGroup {
            id: leftButtonGroup
            spacing: 2
            explicitSpacer: root.buttonSize
            menuButton: menuButtonComponent
            appMenuButton: appMenuButtonComponent
            minimizeButton: minimizeButtonComponent
            maximizeButton: maximizeButtonComponent
            keepBelowButton: keepBelowButtonComponent
            keepAboveButton: keepAboveButtonComponent
            helpButton: helpButtonComponent
            shadeButton: shadeButtonComponent
            allDesktopsButton: stickyButtonComponent
            closeButton: closeButtonComponent
            buttons: options.titleButtonsLeft
            anchors { top: parent.top; left: parent.left }
        }
        Text {
            id: caption
            textFormat: Text.PlainText
            anchors { left: leftButtonGroup.right; right: rightButtonGroup.left; leftMargin: 8; rightMargin: 8; verticalCenter: parent.verticalCenter }
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideMiddle
            text: root.shortCaption(decoration.client.caption).toUpperCase()
            color: root.active ? root.cVoid : root.cCoral
            font.family: "Rajdhani"
            font.weight: Font.Bold
            font.pixelSize: 15
            font.letterSpacing: 1
            renderType: Text.NativeRendering
        }
        ButtonGroup {
            id: rightButtonGroup
            spacing: 2
            explicitSpacer: root.buttonSize
            menuButton: menuButtonComponent
            appMenuButton: appMenuButtonComponent
            minimizeButton: minimizeButtonComponent
            maximizeButton: maximizeButtonComponent
            keepBelowButton: keepBelowButtonComponent
            keepAboveButton: keepAboveButtonComponent
            helpButton: helpButtonComponent
            shadeButton: shadeButtonComponent
            allDesktopsButton: stickyButtonComponent
            closeButton: closeButtonComponent
            buttons: options.titleButtonsRight
            anchors { top: parent.top; right: parent.right }
        }
    }

    Component { id: maximizeButtonComponent; RdButton { buttonType: DecorationOptions.DecorationButtonMaximizeRestore; size: root.buttonSize } }
    Component { id: keepBelowButtonComponent; RdButton { buttonType: DecorationOptions.DecorationButtonKeepBelow; size: root.buttonSize } }
    Component { id: keepAboveButtonComponent; RdButton { buttonType: DecorationOptions.DecorationButtonKeepAbove; size: root.buttonSize } }
    Component { id: helpButtonComponent; RdButton { buttonType: DecorationOptions.DecorationButtonQuickHelp; size: root.buttonSize } }
    Component { id: minimizeButtonComponent; RdButton { buttonType: DecorationOptions.DecorationButtonMinimize; size: root.buttonSize } }
    Component { id: shadeButtonComponent; RdButton { buttonType: DecorationOptions.DecorationButtonShade; size: root.buttonSize } }
    Component { id: stickyButtonComponent; RdButton { buttonType: DecorationOptions.DecorationButtonOnAllDesktops; size: root.buttonSize } }
    Component { id: closeButtonComponent; RdButton { buttonType: DecorationOptions.DecorationButtonClose; size: root.buttonSize } }
    Component { id: appMenuButtonComponent; RdButton { buttonType: DecorationOptions.DecorationButtonApplicationMenu; size: root.buttonSize } }
    Component { id: menuButtonComponent; MenuButton { width: root.buttonSize; height: root.buttonSize } }

    // "Home — Dolphin" -> "Home": drop the trailing application name.
    // KDE apps and Firefox use an em/en dash; a plain " - " is only stripped for known
    // app names, so file names like "report - final.txt" stay intact.
    readonly property var knownApps: ["Google Chrome", "Chromium", "Visual Studio Code", "VSCodium",
                                      "Code - OSS", "Mozilla Firefox", "Brave", "Vivaldi", "Opera"]
    function shortCaption(c) {
        var m = c.match(/^(.*\S)\s+[—–]\s+[^—–]+$/)
        if (m) return m[1]
        for (var i = 0; i < knownApps.length; i++) {
            var suffix = " - " + knownApps[i]
            if (c.length > suffix.length && c.endsWith(suffix)) return c.slice(0, -suffix.length)
        }
        return c
    }

    function applyBorders() {
        borders.setBorders(root.border)
        borders.setTitle(root.titleHeight + root.border)
        maximizedBorders.setBorders(0)
        maximizedBorders.setTitle(root.titleHeight)
        extendedBorders.setAllBorders(4)   // easier resizing with thin borders
    }
    Component.onCompleted: applyBorders()
}

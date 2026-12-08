// Radius Tech HUD — animated Cyberpunk 2077-inspired wallpaper with live system data
import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.plasma5support as P5Support

WallpaperItem {
    id: wp
Rectangle {
    id: root
    // user settings (Configure Desktop and Wallpaper)
    readonly property var cfg: wp.configuration
    readonly property string titleText: ((cfg && cfg.Title) ? cfg.Title : "RADIUS TECH").toUpperCase()
    readonly property string tagText: ((cfg && cfg.Tag) ? cfg.Tag : "RD-OS").toUpperCase()
    readonly property bool showLog: cfg ? cfg.ShowLog !== false : true
    anchors.fill: parent
    color: "#08080c"
    clip: true

    readonly property color cY: "#fcee0a"
    readonly property color cR: "#ff6056"
    readonly property color cRed: "#ff003c"
    readonly property color cC: "#5ef6ff"
    readonly property color cDim: "#964844"
    readonly property color cBg: "#08080c"
    // fonts ship inside the package, so the HUD looks right even without them installed
    FontLoader { id: fHeadBold; source: "../fonts/Rajdhani-Bold.ttf" }
    FontLoader { id: fHeadMed;  source: "../fonts/Rajdhani-Medium.ttf" }
    FontLoader { id: fMono;     source: "../fonts/ShareTechMono-Regular.ttf" }
    readonly property string mono: fMono.status === FontLoader.Ready ? fMono.name : "Share Tech Mono"
    readonly property string head: fHeadBold.status === FontLoader.Ready ? fHeadBold.name : "Rajdhani"
    // data script also ships inside the package (contents/code/sysinfo.sh)
    readonly property string scriptPath: decodeURIComponent(Qt.resolvedUrl("../code/sysinfo.sh").toString().replace(/^file:\/\//, ""))
    readonly property real s: Math.min(width / 1366, height / 768)
    readonly property int histLen: 60
    property int tick: 0          // drives ring rotation
    property int sweep: 0         // scan-bar progress
    property bool sweeping: false
    Timer { interval: 80; running: root.sweeping; repeat: true
        onTriggered: { root.tick++; root.sweep++; if (root.sweep * 14 * root.s > root.height + 120 * root.s) { root.sweeping = false; root.sweep = 0 } } }
    Timer { interval: 9000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.sweeping = true }

    // ---- live data ----
    property var cpuHist: []
    property var rxHist: []
    property var txHist: []
    property real cpuPct: 0
    property real prevBusy: -1
    property real prevIdle: 0
    property real prevRx: -1
    property real prevTx: 0
    property real rxRate: 0
    property real txRate: 0
    property real memUsed: 0
    property real memTotal: 1
    property real swapUsed: 0
    property real swapTotal: 1
    property real diskUsed: 0
    property real diskTotal: 1
    property int uptime: 0
    property string load: "-"
    property string procs: "-"
    property var fans: []
    property string bat: ""
    property real powerW: 0          // battery discharge / charge rate in watts
    property string powerMode: ""    // bat = running on battery, chg = charging, ac = mains
    property real powerIdle: 0       // this machine's measured on-battery range (idle .. busy), watts
    property real powerFull: 0
    property real powerEst: 0        // estimate used on mains, where nothing can be measured
    property string host: "RADIUS TECH"
    property string user: ""
    property string kernel: ""
    property string cores: ""
    property string ip: "OFFLINE"
    property var tops: []
    property var logs: []
    property real interval: 3000

    function human(b) {
        var u = ["B", "K", "M", "G", "T"]; var i = 0
        while (b >= 1024 && i < 4) { b /= 1024; i++ }
        return b.toFixed(i > 1 ? 1 : 0) + u[i]
    }
    function pushHist(arr, v) { var a = arr.slice(); a.push(v); while (a.length > histLen) a.shift(); return a }
    function fmtUp(sec) {
        var d = Math.floor(sec / 86400), h = Math.floor(sec % 86400 / 3600), m = Math.floor(sec % 3600 / 60)
        return (d > 0 ? d + "D " : "") + ("0" + h).slice(-2) + "H " + ("0" + m).slice(-2) + "M"
    }

    // on battery: the measured whole-machine draw. on mains: "~" estimate from the measured on-battery range and
    // CPU load; without that history, just AC (plus the charge rate while charging)
    function powerText() {
        if (!bat) return "AC"
        var w = powerMode === "bat" ? (powerW > 0 ? powerW.toFixed(1) + " W" : "-- W")
              : powerFull > 0 ? "~" + powerEst.toFixed(1) + " W"
              : "AC" + (powerMode === "chg" && powerW > 0 ? " +" + powerW.toFixed(1) + " W" : "")
        return w + "  //  BAT " + bat.toUpperCase().replace(" ", "%  ")
    }

    function parse(out) {
        var lines = out.split("\n"); var t = []; var l = []; var pw = 0; var pm = ""; var pi = 0; var pf = 0
        for (var i = 0; i < lines.length; i++) {
            var eq = lines[i].indexOf("="); if (eq < 0) continue
            var k = lines[i].slice(0, eq), v = lines[i].slice(eq + 1), p = v.split(" ")
            if (k === "cpu") {
                var busy = +p[0], idle = +p[1]
                if (prevBusy >= 0) {
                    var db = busy - prevBusy, di = idle - prevIdle
                    cpuPct = (db + di) > 0 ? 100 * db / (db + di) : 0
                    cpuHist = root.pushHist(cpuHist, cpuPct)
                }
                prevBusy = busy; prevIdle = idle
            } else if (k === "mem") { memUsed = +p[0] * 1024; memTotal = +p[1] * 1024 }
            else if (k === "swap") { swapUsed = +p[0] * 1024; swapTotal = Math.max(1, +p[1] * 1024) }
            else if (k === "net") {
                var rx = +p[0], tx = +p[1]
                if (prevRx >= 0) {
                    rxRate = Math.max(0, (rx - prevRx) / (interval / 1000)); txRate = Math.max(0, (tx - prevTx) / (interval / 1000))
                    rxHist = root.pushHist(rxHist, rxRate); txHist = root.pushHist(txHist, txRate)
                }
                prevRx = rx; prevTx = tx
            }
            else if (k === "disk") { diskUsed = +p[0]; diskTotal = +p[1] }
            else if (k === "uptime") uptime = +v
            else if (k === "load") load = v
            else if (k === "procs") procs = v
            else if (k === "fans") fans = v ? v.split(" ").map(Number) : []
            else if (k === "bat") bat = v
            else if (k === "power") { pw = +p[0] / 1e6; pm = p[1] || "" }
            else if (k === "pmodel") { pi = +p[0] / 1e6; pf = +p[1] / 1e6 }
            else if (k === "host") host = v
            else if (k === "user") user = v
            else if (k === "kernel") kernel = v
            else if (k === "cores") cores = v
            else if (k === "ip") ip = v || "OFFLINE"
            else if (k === "top") t.push(p)
            else if (k === "log") l.push(v)
        }
        tops = t; powerW = pw; powerMode = pm; powerIdle = pi; powerFull = pf
        // smooth over the last 15 s of CPU load so the estimate does not jump around
        var h = cpuHist.slice(-5); var c = 0
        for (var j = 0; j < h.length; j++) c += h[j]
        powerEst = pi + (pf - pi) * (h.length ? c / h.length : cpuPct) / 100
        if (l.length) logs = l.slice(-3)
        cpuCanvas.requestPaint(); netCanvas.requestPaint()
    }

    P5Support.DataSource {
        id: exec
        engine: "executable"
        readonly property string cmd: "bash '" + root.scriptPath.replace(/'/g, "'\\''") + "'"
        connectedSources: [cmd]
        interval: root.interval
        onNewData: (sourceName, data) => root.parse(data["stdout"] || "")
    }

    // ---- static background: grid ----
    Canvas {
        anchors.fill: parent
        onPaint: {
            var g = getContext("2d"); g.clearRect(0, 0, width, height)
            g.strokeStyle = "#16141c"; g.lineWidth = 1
            var st = 48 * root.s
            for (var x = 0; x < width; x += st) { g.beginPath(); g.moveTo(x, 0); g.lineTo(x, height); g.stroke() }
            for (var y = 0; y < height; y += st) { g.beginPath(); g.moveTo(0, y); g.lineTo(width, y); g.stroke() }
        }
        onWidthChanged: requestPaint(); onHeightChanged: requestPaint()
    }

    // corner brackets: kept inside the 60px outer margin so they never cross any text
    Repeater {
        model: [[1, 1], [-1, 1], [1, -1], [-1, -1]]
        Item {
            x: modelData[0] > 0 ? 14 * root.s : root.width - 14 * root.s
            y: modelData[1] > 0 ? 14 * root.s : root.height - 44 * root.s
            Rectangle { color: root.cY; width: 38 * root.s; height: 3 * root.s; x: modelData[0] > 0 ? 0 : -width; y: modelData[1] > 0 ? 0 : -height }
            Rectangle { color: root.cY; width: 3 * root.s; height: 38 * root.s; x: modelData[0] > 0 ? 0 : -width; y: modelData[1] > 0 ? 0 : -height }
        }
    }

    // ================= LEFT COLUMN =================
    Item {
        id: left
        x: 60 * root.s; y: 60 * root.s
        width: 560 * root.s; height: root.height - 120 * root.s

        // yellow title slab with glitch
        Item {
            id: slab
            width: parent.width; height: 150 * root.s
            Canvas {
                anchors.fill: parent
                onPaint: {
                    var g = getContext("2d"); var c = 34 * root.s
                    g.clearRect(0, 0, width, height); g.fillStyle = root.cY
                    g.beginPath(); g.moveTo(0, 0); g.lineTo(width - c, 0); g.lineTo(width, c); g.lineTo(width, height)
                    g.lineTo(160 * root.s, height); g.lineTo(140 * root.s, height - 14 * root.s); g.lineTo(0, height - 14 * root.s); g.closePath(); g.fill()
                }
                onWidthChanged: requestPaint()
            }
            TextMetrics { id: titleMetrics; text: root.titleText; font.family: root.head; font.weight: Font.Bold; font.styleName: "Bold"; font.pixelSize: 88 * root.s }
            // shrink long titles so they always fit inside the slab
            Text { id: title; x: 22 * root.s; y: 4 * root.s + (88 * root.s - font.pixelSize) / 2; text: root.titleText; color: root.cBg; font.family: root.head; font.weight: Font.Bold; font.styleName: "Bold"
                font.pixelSize: Math.max(24 * root.s, Math.min(88 * root.s, 88 * root.s * (slab.width - 70 * root.s) / Math.max(1, titleMetrics.advanceWidth))) }
            Text { x: title.x + glitch.dx; y: title.y; text: title.text; color: root.cRed; opacity: glitch.on ? 0.9 : 0; font: title.font }
            Text { x: title.x - glitch.dx; y: title.y + 3; text: title.text; color: root.cC; opacity: glitch.on ? 0.7 : 0; font: title.font }
            Text { x: 24 * root.s; y: 100 * root.s; color: root.cBg; font.family: root.mono; font.pixelSize: 20 * root.s
                text: root.tagText + " // " + root.user.toUpperCase() + "@" + root.host.toUpperCase() }
            Row { x: parent.width - 110 * root.s; y: 104 * root.s; spacing: 5 * root.s
                Repeater { model: 6; Rectangle { width: 9 * root.s; height: 22 * root.s; color: root.cBg
                    opacity: index < Math.ceil(root.cpuPct / 17) ? 1 : 0.25 } } }
        }

        // clock
        Text { id: clock; y: slab.height + 18 * root.s; color: root.cY; font.family: root.head; font.weight: Font.Bold; font.styleName: "Bold"; font.pixelSize: 96 * root.s
            text: Qt.formatTime(new Date(), "HH:mm") }
        Text { anchors.left: clock.right; anchors.leftMargin: 6 * root.s; anchors.baseline: clock.baseline; color: root.cR
            font.family: root.head; font.weight: Font.Bold; font.styleName: "Bold"; font.pixelSize: 40 * root.s; text: Qt.formatTime(new Date(), ":ss"); id: secs }
        Text { y: clock.y + clock.height - 6 * root.s; color: root.cR; font.family: root.mono; font.pixelSize: 20 * root.s; id: dateT
            text: Qt.formatDate(new Date(), "yyyy.MM.dd // dddd").toUpperCase() }
        Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true
            onTriggered: { var d = new Date(); clock.text = Qt.formatTime(d, "HH:mm"); secs.text = Qt.formatTime(d, ":ss"); dateT.text = Qt.formatDate(d, "yyyy.MM.dd // dddd").toUpperCase() } }

        // system info rows
        Column {
            id: sysinfo
            y: dateT.y + 50 * root.s; width: parent.width; spacing: 5 * root.s
            Text { text: "// SYSTEM.INFO"; color: root.cC; font.family: root.mono; font.pixelSize: 18 * root.s }
            Rectangle { width: parent.width; height: 2 * root.s; color: root.cRed }
            Repeater {
                model: [
                    ["KERNEL", root.kernel],
                    ["UPTIME", root.fmtUp(root.uptime)],
                    ["LOAD", root.load + "   [" + root.cores + " CORES]"],
                    ["PROCS", root.procs],
                    ["NETLINK", root.ip.toUpperCase()],
                    ["FAN.RPM", root.fans.length ? root.fans[0] + " RPM" : "N/A"],
                    ["POWER", root.powerText()]
                ]
                Row {
                    Text { width: 170 * root.s; text: modelData[0]; color: root.cDim; font.family: root.mono; font.pixelSize: 19 * root.s }
                    Text { text: modelData[1]; font.family: root.mono; font.pixelSize: 19 * root.s
                        color: modelData[0] === "FAN.RPM" ? root.cC : root.cR }
                }
            }
        }

        // log
        Column {
            visible: root.showLog
            y: sysinfo.y + sysinfo.height + 26 * root.s; width: parent.width; spacing: 4 * root.s
            Text { text: "// SYS.LOG  ::  LIVE"; color: root.cC; font.family: root.mono; font.pixelSize: 18 * root.s }
            Rectangle { width: parent.width; height: 2 * root.s; color: root.cRed }
            Repeater {
                model: root.logs
                Text { width: left.width; elide: Text.ElideRight; text: "> " + modelData; font.family: root.mono; font.pixelSize: 14 * root.s
                    color: index === root.logs.length - 1 ? root.cY : root.cDim }
            }
            Text { text: "> _"; color: root.cY; font.family: root.mono; font.pixelSize: 14 * root.s
                Timer { interval: 600; running: true; repeat: true; onTriggered: parent.visible = !parent.visible } }
        }
    }

    // ================= RIGHT COLUMN =================
    Item {
        id: right
        x: root.width - width - 60 * root.s; y: 60 * root.s
        width: 620 * root.s; height: root.height - 130 * root.s

        // frame
        Canvas {
            anchors.fill: parent
            onPaint: {
                var g = getContext("2d"); var c = 30 * root.s
                g.clearRect(0, 0, width, height); g.strokeStyle = root.cRed; g.lineWidth = 2 * root.s
                g.beginPath(); g.moveTo(0, 0); g.lineTo(width - c, 0); g.lineTo(width, c); g.lineTo(width, height); g.lineTo(c, height); g.lineTo(0, height - c); g.closePath(); g.stroke()
            }
            onWidthChanged: requestPaint(); onHeightChanged: requestPaint()
        }

        Column {
            anchors.fill: parent; anchors.margins: 22 * root.s
            spacing: 10 * root.s

            // CPU
            Item {
                width: parent.width; height: 34 * root.s
                Text { text: "// CPU.LOAD"; color: root.cC; font.family: root.mono; font.pixelSize: 18 * root.s; anchors.bottom: parent.bottom }
                Text { anchors.right: parent.right; anchors.bottom: parent.bottom; text: root.cpuPct.toFixed(0) + "%"
                    color: root.cpuPct > 80 ? root.cRed : root.cY; font.family: root.head; font.weight: Font.Bold; font.styleName: "Bold"; font.pixelSize: 40 * root.s }
            }
            Canvas {
                id: cpuCanvas
                width: parent.width; height: 130 * root.s
                onPaint: {
                    var g = getContext("2d"); g.clearRect(0, 0, width, height)
                    g.strokeStyle = "#2a1a20"; g.lineWidth = 1
                    for (var q = 1; q < 4; q++) { g.beginPath(); g.moveTo(0, height * q / 4); g.lineTo(width, height * q / 4); g.stroke() }
                    var h = root.cpuHist; if (h.length < 2) return
                    var step = width / (root.histLen - 1), off = (root.histLen - h.length) * step
                    g.beginPath(); g.moveTo(off, height)
                    for (var i = 0; i < h.length; i++) g.lineTo(off + i * step, height - h[i] / 100 * height)
                    g.lineTo(off + (h.length - 1) * step, height); g.closePath()
                    g.fillStyle = Qt.rgba(0.37, 0.96, 1, 0.12); g.fill()
                    g.beginPath()
                    for (i = 0; i < h.length; i++) { var px = off + i * step, py = height - h[i] / 100 * height; i ? g.lineTo(px, py) : g.moveTo(px, py) }
                    g.strokeStyle = root.cC; g.lineWidth = 2 * root.s; g.stroke()
                }
            }

            // bars
            Repeater {
                model: [
                    ["MEM", root.memUsed, root.memTotal],
                    ["SWAP", root.swapUsed, root.swapTotal],
                    ["DISK /", root.diskUsed, root.diskTotal]
                ]
                Item {
                    width: parent.width; height: 26 * root.s
                    property real frac: modelData[2] > 0 ? modelData[1] / modelData[2] : 0
                    Text { width: 90 * root.s; text: modelData[0]; color: root.cDim; font.family: root.mono; font.pixelSize: 17 * root.s; anchors.verticalCenter: parent.verticalCenter }
                    Row {
                        x: 90 * root.s; anchors.verticalCenter: parent.verticalCenter; spacing: 3 * root.s
                        Repeater {
                            model: 30
                            Rectangle { width: 8 * root.s; height: 16 * root.s
                                color: index < Math.round(frac * 30) ? (frac > 0.85 ? root.cRed : root.cY) : "#1e1a22" }
                        }
                    }
                    Text { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; color: root.cR; font.family: root.mono; font.pixelSize: 16 * root.s
                        text: root.human(modelData[1]) + " / " + root.human(modelData[2]) }
                }
            }

            // NET
            Item {
                width: parent.width; height: 26 * root.s
                Text { text: "// NET.TRAFFIC"; color: root.cC; font.family: root.mono; font.pixelSize: 18 * root.s; anchors.bottom: parent.bottom }
                Text { anchors.right: parent.right; anchors.bottom: parent.bottom; font.family: root.mono; font.pixelSize: 17 * root.s; textFormat: Text.StyledText
                    text: "<font color='" + root.cC + "'>▼ " + root.human(root.rxRate) + "/s</font>   <font color='" + root.cY + "'>▲ " + root.human(root.txRate) + "/s</font>" }
            }
            Canvas {
                id: netCanvas
                width: parent.width; height: 80 * root.s
                function line(g, h, max, col) {
                    if (h.length < 2) return
                    var step = width / (root.histLen - 1), off = (root.histLen - h.length) * step
                    g.beginPath()
                    for (var i = 0; i < h.length; i++) { var px = off + i * step, py = height - 2 - h[i] / max * (height - 4); i ? g.lineTo(px, py) : g.moveTo(px, py) }
                    g.strokeStyle = col; g.lineWidth = 2 * root.s; g.stroke()
                }
                onPaint: {
                    var g = getContext("2d"); g.clearRect(0, 0, width, height)
                    g.strokeStyle = "#2a1a20"; g.lineWidth = 1; g.strokeRect(0, 0, width, height)
                    var m = 1024; root.rxHist.concat(root.txHist).forEach(function (v) { if (v > m) m = v })
                    line(g, root.rxHist, m * 1.1, root.cC); line(g, root.txHist, m * 1.1, root.cY)
                }
            }

            // top processes
            Text { text: "// ACTIVE.PROCESSES"; color: root.cC; font.family: root.mono; font.pixelSize: 18 * root.s }
            Repeater {
                model: root.tops
                Row {
                    Text { width: 300 * root.s; elide: Text.ElideRight; text: modelData[2]; color: index === 0 ? root.cY : root.cR; font.family: root.mono; font.pixelSize: 16 * root.s }
                    Text { width: 130 * root.s; text: "CPU " + modelData[0] + "%"; color: root.cR; font.family: root.mono; font.pixelSize: 16 * root.s }
                    Text { text: "MEM " + modelData[1] + "%"; color: root.cDim; font.family: root.mono; font.pixelSize: 16 * root.s }
                }
            }
        }
    }

    // rotating ring near the CPU number
    Item {
        x: right.x + right.width - 190 * root.s; y: right.y + 18 * root.s; width: 50 * root.s; height: width
        Canvas {
            id: ring; anchors.fill: parent
            onPaint: {
                var g = getContext("2d"); g.clearRect(0, 0, width, height); g.lineWidth = 3 * root.s
                for (var i = 0; i < 6; i++) { g.beginPath(); g.strokeStyle = i % 2 ? root.cC : root.cY
                    g.arc(width / 2, height / 2, width / 2 - 3 * root.s, i * Math.PI / 3, i * Math.PI / 3 + 0.7); g.stroke() }
            }
            rotation: root.tick * 5
        }
        Text { anchors.centerIn: parent; text: root.cores; color: root.cY; font.family: root.head; font.weight: Font.Bold; font.styleName: "Bold"; font.pixelSize: 20 * root.s }
    }

    // ---- moving scan bar ----
    Rectangle {
        width: parent.width; height: 120 * root.s
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.9; color: Qt.rgba(0.37, 0.96, 1, 0.05) }
            GradientStop { position: 1.0; color: Qt.rgba(0.37, 0.96, 1, 0.18) }
        }
        y: -height + root.sweep * 14 * root.s
        visible: root.sweeping
    }

    // ---- glitch controller ----
    QtObject {
        id: glitch
        property bool on: false
        property real dx: 0
    }
    Rectangle { id: gBar; visible: glitch.on; width: root.width * (0.3 + Math.random() * 0.4); height: 6 * root.s; color: root.cRed; opacity: 0.8 }
    Rectangle { id: gBar2; visible: glitch.on; width: root.width * 0.25; height: 3 * root.s; color: root.cC; opacity: 0.8 }
    Timer {
        id: gTimer; interval: 3000; running: true; repeat: true
        onTriggered: {
            glitch.dx = (4 + Math.random() * 8) * root.s
            gBar.y = Math.random() * root.height; gBar.x = Math.random() * root.width * 0.5
            gBar2.y = Math.random() * root.height; gBar2.x = Math.random() * root.width * 0.6
            glitch.on = true; gOff.start()
            interval = 2500 + Math.random() * 5000
        }
    }
    Timer { id: gOff; interval: 140; onTriggered: glitch.on = false }

    // scanlines overlay (static)
    Canvas {
        anchors.fill: parent; opacity: 0.35
        onPaint: { var g = getContext("2d"); g.clearRect(0, 0, width, height); g.fillStyle = "#000"; for (var y = 0; y < height; y += 4) g.fillRect(0, y, width, 1) }
        onWidthChanged: requestPaint(); onHeightChanged: requestPaint()
    }
}
}

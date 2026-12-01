import QtQuick

// Cone volume slider: grows from a thin left end to a tall right end.
Item {
    id: root
    property int volume: 80      // 0..125 (125 = max)
    property int maxVolume: 125
    signal volumeRequested(int v)
    width: 70; height: 22
    readonly property real frac: Math.min(1, volume / maxVolume)

    Canvas {
        id: cv
        anchors.fill: parent
        onPaint: {
            var c = getContext("2d"); c.reset()
            var w = width, h = height
            function cone(x1, col) {
                c.beginPath()
                c.moveTo(0, h / 2 + 2); c.lineTo(0, h / 2 - 1)
                var top = h / 2 - 1 - (h / 2 - 3) * (x1 / w)
                var bot = h / 2 + 2 + (h / 2 - 4) * (x1 / w)
                c.lineTo(x1, top); c.lineTo(x1, bot); c.lineTo(0, h / 2 + 2)
                c.closePath(); c.fillStyle = col; c.fill()
            }
            cone(w, T.BG_B1)
            var g = c.createLinearGradient(0, 0, w, 0)
            g.addColorStop(0, "#7A9A1A"); g.addColorStop(1, T.Accent_Main)
            cone(w * root.frac, g)
        }
    }
    onFracChanged: cv.requestPaint()
    Component.onCompleted: cv.requestPaint()

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        function set(x) { root.volumeRequested(Math.round(Math.max(0, Math.min(1, x / width)) * root.maxVolume)) }
        onPressed: (e) => set(e.x)
        onPositionChanged: (e) => { if (pressed) set(e.x) }
        onWheel: (w) => root.volumeRequested(Math.max(0, Math.min(root.maxVolume, root.volume + (w.angleDelta.y > 0 ? 5 : -5))))
    }
}

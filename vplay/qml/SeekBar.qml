import QtQuick

// Thick seek bar: dark track, brown played fill, orange handle, frame preview on hover.
Item {
    id: root
    property int position: 0
    property int duration: 0
    signal seekRequested(int ms)
    height: 24

    readonly property real ratio: duration > 0 ? Math.min(1, position / duration) : 0
    property real dragRatio: -1
    readonly property real shown: dragRatio >= 0 ? dragRatio : ratio

    Rectangle {
        id: track
        anchors.fill: parent
        anchors.topMargin: 2; anchors.bottomMargin: 2
        radius: 3
        color: T.BG_B1
        border.color: T.FG_A4; border.width: 1
        Rectangle {
            width: Math.max(0, (track.width - 8) * root.shown) + 4
            height: parent.height - 4; x: 2; y: 2
            radius: 2
            color: "#65390B"
        }
        Rectangle {
            id: handle
            width: 4; height: parent.height - 4; y: 2
            x: 2 + (track.width - 8) * root.shown
            radius: 2
            color: T.Accent_Main
        }
    }

    function msAt(x) { return Math.round(Math.max(0, Math.min(1, x / width)) * duration) }
    function fmt(ms) {
        var s = Math.floor(ms / 1000)
        var h = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60), r = s % 60
        return (h < 10 ? "0" : "") + h + ":" + (m < 10 ? "0" : "") + m + ":" + (r < 10 ? "0" : "") + r
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: (e) => root.dragRatio = Math.max(0, Math.min(1, e.x / width))
        onPositionChanged: (e) => { if (pressed) root.dragRatio = Math.max(0, Math.min(1, e.x / width)) }
        onReleased: (e) => {
            root.seekRequested(root.msAt(e.x)); root.dragRatio = -1
        }
    }

    // hover preview
    Rectangle {
        id: preview
        visible: ma.containsMouse && root.duration > 0
        width: 170; height: 118
        radius: 8
        color: T.BG_A3
        border.color: T.FG_A4
        x: Math.max(0, Math.min(root.width - width, ma.mouseX - width / 2))
        y: -height - 8
        z: 10
        property string src: ""
        Timer { id: deb; interval: 120; onTriggered: preview.src = Thumbs.frame(Player.currentPath, root.msAt(ma.mouseX)) }
        Connections { target: ma; function onMouseXChanged() { if (ma.containsMouse) deb.restart() } }
        Image {
            x: 6; y: 6; width: parent.width - 12; height: 82
            source: preview.src
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom; anchors.bottomMargin: 8
            text: root.fmt(root.msAt(ma.mouseX))
            color: T.FG_1; font.pixelSize: 13
        }
    }
}

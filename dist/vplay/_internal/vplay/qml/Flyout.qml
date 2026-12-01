import QtQuick
import QtQuick.Layouts

// Phase 4: quick audio / subtitle popover anchored above the bottom bar.
Rectangle {
    id: root
    property string kind: "audio"          // "audio" | "subtitles"
    property var tracks: []
    width: 260
    height: Math.min(360, list.contentHeight + header.height + 24)
    radius: 10
    color: T.BG_A3
    border.color: T.FG_A4
    signal picked(int id)
    signal loadFile()

    function refresh() { tracks = kind === "audio" ? Player.audioTracks() : Player.subtitleTracks() }
    onVisibleChanged: if (visible) refresh()
    onKindChanged: refresh()

    Item {
        id: header
        x: 12; y: 10; width: parent.width - 24; height: 28
        Text { text: root.kind === "audio" ? "Audio" : "Subtitles"; color: T.FG_1; font.pixelSize: 14
               anchors.verticalCenter: parent.verticalCenter }
        Text {
            visible: root.kind === "subtitles"
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            text: "Load file…"; color: T.Accent_Bright; font.pixelSize: 13
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.loadFile() }
        }
    }
    ListView {
        id: list
        x: 6; y: header.y + header.height + 4
        width: parent.width - 12; height: parent.height - y - 8
        clip: true
        model: root.tracks
        delegate: Rectangle {
            width: list.width; height: 32; radius: 6
            color: hov.containsMouse ? T.BG_A1 : "transparent"
            Text { x: 10; anchors.verticalCenter: parent.verticalCenter; text: modelData.name
                   color: T.FG_2; font.pixelSize: 13; elide: Text.ElideRight; width: parent.width - 20 }
            MouseArea { id: hov; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: root.picked(modelData.id) }
        }
        Text { visible: list.count === 0; anchors.centerIn: parent; text: "No tracks"; color: T.FG_A3; font.pixelSize: 13 }
    }
}

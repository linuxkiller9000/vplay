import QtQuick
import QtQuick.Layouts

// Phase 5: four-tab quick settings sidebar (Subtitles, Audio, Video, Playback).
Rectangle {
    id: root
    color: T.BG_A3
    property int tab: 0
    readonly property var tabs: [
        {icon: "subtitles", label: "Subtitles"}, {icon: "audio", label: "Audio"},
        {icon: "video", label: "Video"}, {icon: "playback", label: "Playback"}]

    ColumnLayout {
        anchors.fill: parent; anchors.margins: 12; spacing: 12
        RowLayout {
            Layout.fillWidth: true; spacing: 6
            Repeater {
                model: root.tabs
                delegate: Rectangle {
                    Layout.fillWidth: true; height: 36; radius: 8
                    color: root.tab === index ? T.BG_AccentBright : "transparent"
                    border.color: root.tab === index ? T.Accent_DIm : T.FG_A4
                    Icon { anchors.centerIn: parent; size: 20; name: modelData.icon; onClicked: root.tab = index }
                }
            }
        }
        Text { text: root.tabs[root.tab].label; color: T.FG_1; font.pixelSize: 16 }

        // Subtitles / Audio: track list
        ListView {
            visible: root.tab < 2
            Layout.fillWidth: true; Layout.fillHeight: true; clip: true
            model: root.tab === 0 ? Player.subtitleTracks() : Player.audioTracks()
            delegate: Rectangle {
                width: ListView.view.width; height: 32; radius: 6
                color: m.containsMouse ? T.BG_A1 : "transparent"
                Text { x: 8; anchors.verticalCenter: parent.verticalCenter; text: modelData.name; color: T.FG_2; font.pixelSize: 13 }
                MouseArea { id: m; anchors.fill: parent; hoverEnabled: true
                            onClicked: root.tab === 0 ? Player.setSubtitleTrack(modelData.id) : Player.setAudioTrack(modelData.id) }
            }
        }
        // Video / Playback
        Column {
            visible: root.tab >= 2
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 8
            Text { visible: root.tab === 3; text: "Speed"; color: T.FG_A2; font.pixelSize: 13 }
            Flow {
                visible: root.tab === 3; width: parent.width; spacing: 6
                Repeater {
                    model: [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]
                    delegate: Rectangle {
                        width: 52; height: 30; radius: 6; color: T.BG_A1; border.color: T.FG_A4
                        Text { anchors.centerIn: parent; text: modelData + "x"; color: T.FG_2; font.pixelSize: 13 }
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Player.setSpeed(modelData) }
                    }
                }
            }
            Text { visible: root.tab === 2; text: "Video options arrive with the next stage"; color: T.FG_A3; font.pixelSize: 13 }
        }
    }
}

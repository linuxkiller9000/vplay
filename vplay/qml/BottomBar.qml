import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root
    height: 54
    color: "transparent"
    signal toggleQueue()

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 16; anchors.rightMargin: 16
        spacing: 14

        Icon { name: "previous"; size: 24; onClicked: Player.previous() }
        Rectangle {
            width: 40; height: 28; radius: 6
            color: T.FG_A4
            Icon { anchors.centerIn: parent; name: Player.playing ? "pause" : "play"; size: 24
                   onClicked: Player.toggle() }
        }
        Icon { name: "next"; size: 24; onClicked: Player.next() }

        Text { text: seek.fmt(Player.position); color: T.FG_2; font.pixelSize: 15; font.family: "Inter" }
        SeekBar {
            id: seek
            Layout.fillWidth: true
            position: Player.position; duration: Player.duration
            onSeekRequested: (ms) => Player.seek(ms)
        }
        Text { text: seek.fmt(Player.duration); color: T.FG_2; font.pixelSize: 15; font.family: "Inter" }

        Icon { name: "volume-high"; size: 24; onClicked: Player.setVolume(Player.volume > 0 ? 0 : 80) }
        ConeVolume { volume: Player.volume; onVolumeRequested: (v) => Player.setVolume(v) }

        Icon { name: "audio"; size: 24; onClicked: Ui.flyout = Ui.flyout === "audio" ? "" : "audio" }
        Icon { name: "subtitles"; size: 24; onClicked: Ui.flyout = Ui.flyout === "subtitles" ? "" : "subtitles" }
        Icon { name: "settings"; size: 24; onClicked: Ui.sidebar = !Ui.sidebar }
        Icon { name: "queue"; size: 24; onClicked: Ui.library = !Ui.library }
    }
}

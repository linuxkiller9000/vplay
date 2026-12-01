import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtMultimedia
import QtQuick.Layouts

Window {
    id: win
    width: 1280; height: 720
    visible: true
    title: "vplay"
    color: T.BG_B2
    flags: Qt.Window | Qt.FramelessWindowHint

    Connections { target: Ui; function onWindowAction(a) {
        if (a === "fullscreen") win.visibility = win.visibility === Window.FullScreen ? Window.Windowed : Window.FullScreen
        else if (a === "maximize") win.visibility = win.visibility === Window.Maximized ? Window.Windowed : Window.Maximized
        else if (a === "minimize") win.showMinimized()
        else if (a === "pip") {
            win.pip = !win.pip
            win.flags = win.pip ? (Qt.Window | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint) : (Qt.Window | Qt.FramelessWindowHint)
            win.width = win.pip ? 480 : 1280; win.height = win.pip ? 270 : 720
            win.visible = true
        }
    } }

    property bool pip: false
    property bool controlsVisible: true
    Timer { id: hide; interval: 3000; onTriggered: if (Player.playing && Ui.autoHide && !Ui.sidebar) win.controlsVisible = false }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0
        TopBar { id: top; Layout.fillWidth: true; win: win; opacity: win.controlsVisible ? 1 : 0
                 Behavior on opacity { NumberAnimation { duration: 150 } } }
        RowLayout {
            Layout.fillWidth: true; Layout.fillHeight: true
            spacing: 0
            Rectangle {
                id: frame
                Layout.fillWidth: true; Layout.fillHeight: true
                Layout.leftMargin: 8; Layout.rightMargin: 8
                radius: 10; color: "black"; clip: true
                VideoOutput { id: vo; objectName: "video"; anchors.fill: parent }
                // Music mode: cover art and title when the file is audio only
                Item {
                    id: music
                    anchors.fill: parent
                    visible: Lib.isAudio(Player.currentPath)
                    Rectangle { anchors.fill: parent; color: T.BG_A5 }
                    Image {
                        id: cov
                        anchors.centerIn: parent
                        width: Math.min(parent.width, parent.height) * 0.6; height: width
                        source: Lib.cover(Player.currentPath)
                        fillMode: Image.PreserveAspectCrop
                        visible: status === Image.Ready
                    }
                    Icon { anchors.centerIn: parent; size: 96; name: "music"; visible: !cov.visible }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom; anchors.bottomMargin: 24
                           text: Player.title; color: T.FG_1; font.pixelSize: 20 }
                }
                Text { anchors.centerIn: parent; visible: Player.title === ""; color: T.FG_A3
                       text: "Drop a file here or press O"; font.pixelSize: 18 }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onPositionChanged: { win.controlsVisible = true; hide.restart() }
                    onClicked: Player.toggle()
                    onDoubleClicked: Ui.toggleFullscreen()
                }
                DropArea { anchors.fill: parent; onDropped: (d) => { if (d.hasUrls) Player.open(d.urls[0].toString()) } }
            }
            Library { id: lib; visible: Ui.library; Layout.fillHeight: true; Layout.preferredWidth: 320 }
            Sidebar { id: side; visible: Ui.sidebar; Layout.fillHeight: true; Layout.preferredWidth: 360 }
        }
        BottomBar { Layout.fillWidth: true; opacity: win.controlsVisible ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 150 } } }
    }

    Modal { id: ov; anchors.fill: parent }
    Component.onCompleted: if (!Ui.seenWelcome) Ui.overlay = "welcome"

    Flyout {
        id: fly
        visible: Ui.flyout !== ""
        kind: Ui.flyout === "subtitles" ? "subtitles" : "audio"
        anchors.right: parent.right; anchors.rightMargin: 120
        anchors.bottom: parent.bottom; anchors.bottomMargin: 64
        z: 20
        onPicked: (id) => { kind === "audio" ? Player.setAudioTrack(id) : Player.setSubtitleTrack(id); Ui.flyout = "" }
        onLoadFile: { Ui.openSubtitleDialog(); Ui.flyout = "" }
    }

    Shortcut { sequence: "Space"; onActivated: Player.toggle() }
    Shortcut { sequence: "F"; onActivated: Ui.toggleFullscreen() }
    Shortcut { sequence: "Left"; onActivated: Player.seek(Player.position - 5000) }
    Shortcut { sequence: "Right"; onActivated: Player.seek(Player.position + 5000) }
    Shortcut { sequence: "Up"; onActivated: Player.setVolume(Player.volume + 5) }
    Shortcut { sequence: "Down"; onActivated: Player.setVolume(Player.volume - 5) }
    Shortcut { sequence: "N"; onActivated: Player.next() }
    Shortcut { sequence: "P"; onActivated: Player.previous() }
    Shortcut { sequence: "K"; onActivated: Ui.overlay = Ui.overlay === "hotkeys" ? "" : "hotkeys" }
    Shortcut { sequence: "L"; onActivated: Ui.library = !Ui.library }
    Shortcut { sequence: "S"; onActivated: Ui.sidebar = !Ui.sidebar }
    Shortcut { sequence: "O"; onActivated: Ui.openDialog() }
    Shortcut { sequence: "Esc"; onActivated: if (Ui.overlay !== "") Ui.overlay = ""; else if (Ui.flyout !== "") Ui.flyout = ""; else if (win.visibility === Window.FullScreen) Ui.toggleFullscreen() }
}
